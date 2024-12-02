/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

import std.io.ByteBuffer
import std.io.readToEnd
import std.io.InputStream
import std.io.OutputStream
import std.io.IOException

public class SnappyFramedInputStream <: InputStream {
    private let crc32 = SnappyFramed.getCRC32C()

    private let rbc: ByteBuffer

    private let frameHeader: Array<Byte>

    private let verifyChecksums: Bool

    private let bufferPool: BufferPool

    private var input: ByteBuffer = ByteBuffer()

    private var uncompressedDirect: Array<Byte> = NONE_ARRAY

    private var closed: Bool = false

    private var eof: Bool = false

    private var valid: Int32 = 0

    private var position: Int32 = 0

    private var buffer: ByteBuffer = ByteBuffer()

    public init(input: ByteBuffer, bufferPool: BufferPool) {
        this(input, true, bufferPool)
    }

    public init(input: ByteBuffer) {
        this(input, true)
    }

    public init(input: ByteBuffer, verifyChecksums: Bool) {
        this(input, verifyChecksums, DefaultPoolFactory.getDefaultPool())
    }

    public init(input: ByteBuffer, verifyChecksums: Bool, bufferPool: BufferPool) {
        this.bufferPool = bufferPool
        this.rbc = input
        this.verifyChecksums = verifyChecksums
        this.frameHeader = Array<Byte>(4, repeat: 0)
        allocateBuffersBasedOnSize(SnappyFramedOutputStream.MAX_BLOCK_SIZE + 5)
        let expectedHeader = SnappyFramed.HEADER_BYTES
        let actualHeader = Array<UInt8>(expectedHeader.size) {_ => 0}
        let actualBuffer = actualHeader
        let read = SnappyFramed.readBytes(input, actualBuffer)
        if (read < Int32(expectedHeader.size)) {
            throw IOException("encountered EOF while reading stream header")
        }
        if (expectedHeader != actualHeader) {
            throw IOException("invalid stream header")
        }
    }

    private func allocateBuffersBasedOnSize(size: Int32): Unit {
        bufferPool.releaseArray(input)

        bufferPool.releaseArray(buffer)
        input = bufferPool.allocateArray(size)
        let maxCompressedLength: Int32 = Int32(Snappy.maxCompressedLength(UIntNative(size)))
        uncompressedDirect = Array<Byte>(Int64(maxCompressedLength)) {_ => 0}
        buffer = bufferPool.allocateArray(maxCompressedLength)
    }

    public func read(): Int32 {
        if (closed) {
            return -1
        }
        if (!ensureBuffer()) {
            return -1
        }
        return Int32(buffer.bytes()[Int64(match (0) {
                case _ =>
                    position++;
                    position - 1
            })]) & 255
    }

    public func read(output: Array<UInt8>, offset: Int64, length: Int64): Int64 {
        if (offset < 0 || length < 0 || offset + length > (output.size)) {
            throw IllegalArgumentException("invalid offset [${offset}] and length [${length}]")
        }
        if (closed) {
            throw IOException("Stream is closed")
        }
        if (length == 0) {
            return 0
        }
        if (!ensureBuffer()) {
            return -1
        }
        let size = min(length, Int64(available()))
        buffer.bytes().copyTo(output, Int64(position), (offset), (size))
        position += Int32(size)
        return size
    }

    public func available(): Int32 {
        if (closed) {
            return 0
        }
        return valid - position
    }

    public func isOpen(): Bool {
        return !closed
    }

    public func read(dst: Array<Byte>): Int64 {
        read(dst, 0, dst.size)
    }

    public func transferTo(wbc: ByteBuffer): Int64 {
        if (closed) {
            throw IOException("Stream is closed")
        }
        let bb = buffer
        var totTransfered = 0
        while (ensureBuffer()) {
            wbc.write(readToEnd(bb))
            let written = Int32(bb.length) - position
            position += written
            totTransfered += Int64(written)
        }
        return totTransfered
    }

    public func close(): Unit {
        if (!closed) {
            closed = true
            bufferPool.releaseArray(input)
            input.clear()
            uncompressedDirect = NONE_ARRAY
            bufferPool.releaseArray(buffer)
            buffer.clear()
        }
    }

    private func ensureBuffer(): Bool {
        if (available() > 0) {
            return true
        }
        if (eof) {
            return false
        }
        if (!readBlockHeader()) {
            eof = true
            return false
        }
        let frameMetaData = getFrameMetaData(frameHeader)
        if ((SnappyFramedInputStream_FrameAction.SKIP == frameMetaData.frameAction)) {
            SnappyFramed.skip(rbc, frameMetaData.length, buffer.bytes())
            return ensureBuffer()
        }
        if (frameMetaData.length > Int32(input.capacity)) {
            allocateBuffersBasedOnSize(frameMetaData.length)
        }
        input.clear()
        var temp = Array<Byte>(Int64(frameMetaData.length)) { _=> 0}
        let actualRead = rbc.read(temp)
        input.write(temp)
        if (actualRead != Int64(frameMetaData.length)) {
            throw IOException("unexpectd EOF when reading frame")
        }
        let frameData = getFrameData(input.bytes())
        if ((SnappyFramedInputStream_FrameAction.UNCOMPRESS == frameMetaData.frameAction)) {
            let uncompressedLength = Snappy.uncompressedLength(input.bytes())
            if (Int64(uncompressedLength) > uncompressedDirect.size) {
                bufferPool.releaseArray(buffer)
                uncompressedDirect = Array<Byte>(uncompressedLength) {_ => 0}
                buffer = bufferPool.allocateArray(Int32(uncompressedLength))
            }
            uncompressedDirect.fill(0)
            this.valid = Snappy.uncompress(input.bytes()[Int64(frameData.offset)..], uncompressedDirect)
            buffer.write(uncompressedDirect[..Int64(valid)])
            this.position = 0
        } else {
            buffer.clear()
            this.position = 0
            this.valid = Int32(input.length) - frameData.offset
            buffer.write(input.bytes()[Int64(frameData.offset)..])
        }
        if (verifyChecksums) {
            let actualCrc32c = SnappyFramed.maskedCrc32c(crc32, buffer.bytes(), position, valid - position)
            if (frameData.checkSum != actualCrc32c) {
                throw IOException("Corrupt input: invalid checksum")
            }
        }
        return true
    }

    private func readBlockHeader(): Bool {
        frameHeader.fill(0)
        let read = SnappyFramed.readBytes(rbc, frameHeader)
        if (read == 0) {
            return false
        }
        if (read < Int32(frameHeader.size)) {
            throw IOException("encountered EOF while reading block header")
        }
        return true
    }

    private func getFrameMetaData(frameHeader: Array<Byte>): SnappyFramedInputStream_FrameMetaData {
        let frameHeaderArray = frameHeader
        var length = (Int32(frameHeaderArray[1]) & 255)
        length |= ((Int32(frameHeaderArray[2]) & 255) << 8)
        length |= ((Int32(frameHeaderArray[3]) & 255) << 16)
        var minLength: Int32 = 0
        var frameAction: SnappyFramedInputStream_FrameAction = SnappyFramedInputStream_FrameAction.SKIP
        let flag = Int32(frameHeaderArray[0]) & 255
        match (flag) {
            case 0 =>
                frameAction = SnappyFramedInputStream_FrameAction.UNCOMPRESS
                minLength = 5
            case 1 =>
                frameAction = SnappyFramedInputStream_FrameAction.RAW
                minLength = 5
            case 255 =>
                if (length != 6) {
                    throw IOException("stream identifier chunk with invalid length: ${length}")
                }
                frameAction = SnappyFramedInputStream_FrameAction.SKIP
                minLength = 6
            case _ =>
                if (flag <= 127) {
                    throw IOException("unsupported unskippable chunk: ${flag}")
                }
                frameAction = SnappyFramedInputStream_FrameAction.SKIP
                minLength = 0
        }
        if (length < minLength) {
            throw IOException("invalid length: ${length} for chunk flag:  ${flag}")
        }
        return SnappyFramedInputStream_FrameMetaData(frameAction, length)
    }

    private func getFrameData(content: Array<Byte>): SnappyFramedInputStream_FrameData {
        return SnappyFramedInputStream_FrameData(getCrc32c(content), 4)
    }

    private func getCrc32c(content: Array<Byte>): Int32 {
        return (Int32(content[0] & 0xFF) << 24) | // 最高位
            (Int32(content[1] & 0xFF) << 16) | (Int32(content[2] & 0xFF) << 8) | (Int32(content[3] &
            0xFF));
    }
}

class SnappyFramedInputStream_FrameAction <: Enum<SnappyFramedInputStream_FrameAction> {
    /**
     * Creates a Snappy input stream to read data from the specified underlying
     * input stream.
     * <p>
     * Uses {@link DefaultPoolFactory} to obtain {@link BufferPool} for buffers.
     * </p>
     *
     * @param in the underlying input stream. Must not be {@code null}.
     * @param verifyChecksums if true, checksums in input stream will be verified
     * @throws IOException
     */
    public static let RAW = SnappyFramedInputStream_FrameAction("RAW", 0)

    /**
     * Creates a Snappy input stream to read data from the specified underlying
     * channel.
     *
     * @param in the underlying readable channel. Must not be {@code null}.
     * @param bufferPool Used to obtain buffer instances. Must not be {@code null}.
     * @throws IOException
     */
    public static let SKIP = SnappyFramedInputStream_FrameAction("SKIP", 1)

    /**
     * Creates a Snappy input stream to read data from the specified underlying
     * channel.
     * <p>
     * Uses {@link DefaultPoolFactory} to obtain {@link BufferPool} for buffers.
     * </p>
     *
     * @param in the underlying readable channel. Must not be {@code null}.
     * @throws IOException
     */
    public static let UNCOMPRESS = SnappyFramedInputStream_FrameAction("UNCOMPRESS", 2)

    private static func _values(): Array<SnappyFramedInputStream_FrameAction> {
        return [SnappyFramedInputStream_FrameAction.RAW, SnappyFramedInputStream_FrameAction.SKIP,
            SnappyFramedInputStream_FrameAction.UNCOMPRESS]
    }

    private static let _VALUES = SnappyFramedInputStream_FrameAction._values()

    public static func values(): Array<SnappyFramedInputStream_FrameAction> {
        return _VALUES.clone()
    }

    private init(_enum_name: String, _enum_ordinal: Int32) {
        super(_enum_name, _enum_ordinal)
    }
}

class SnappyFramedInputStream_FrameMetaData {
    let length: Int32

    let frameAction: SnappyFramedInputStream_FrameAction

    public init(frameAction: SnappyFramedInputStream_FrameAction, length: Int32) {
        this.frameAction = frameAction
        this.length = length
    }
}

public class SnappyFramedInputStream_FrameData {
    let checkSum: Int32

    let offset: Int32

    public init(checkSum: Int32, offset: Int32) {
        this.checkSum = checkSum
        this.offset = offset
    }
}
