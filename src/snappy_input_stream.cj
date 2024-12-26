/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

import std.io.InputStream
import std.io.IOException
import std.io.ByteBuffer

public class SnappyInputStream <: InputStream {
    public static let MAX_CHUNK_SIZE: Int32 = 512 * 1024 * 1024

    private var finishedReading = false

    protected let input: InputStream

    private let maxChunkSize: Int32

    private var compressed: Array<UInt8> = Array<UInt8>()

    private var uncompressed: Array<UInt8> = Array<UInt8>()

    private var uncompressedCursor = 0

    private var uncompressedLimit = 0

    private var header: Array<UInt8> = Array<UInt8>(Int64(SnappyCodec.headerSize())) {_ => 0}

    public init(input: InputStream) {
        this(input, MAX_CHUNK_SIZE)
    }

    public init(input: InputStream, maxChunkSize: Int32) {
        this.maxChunkSize = maxChunkSize
        this.input = input
        readHeader()
    }

    public func close(): Unit {
        compressed = Array<UInt8>()
        uncompressed = Array<UInt8>()
    }

    public func read(b: Array<Byte>): Int64 {
        return this.read(b, 0, b.size)
    }

    protected func readHeader(): Unit {
        var readBytes = 0
        readBytes = input.read(header)
        if (readBytes == 0) {
            throw SnappyIOException(SnappyErrorCode.EMPTY_INPUT, "Cannot decompress empty stream")
        }
        if (readBytes < (header.size) || !SnappyCodec.hasMagicHeaderPrefix(header)) {
            readFully(header, readBytes)
            return
        }
    }

    private static func isValidHeader(header: Array<UInt8>): Bool {
        let stream = ByteBuffer()
        stream.read(header)
        let codec = SnappyCodec.readHeader(stream)
        if (codec.isValidMagicHeader()) {
            if (codec.version < SnappyCodec.MINIMUM_COMPATIBLE_VERSION) {
                throw SnappyIOException(
                    SnappyErrorCode.INCOMPATIBLE_VERSION,
                    "Compressed with an incompatible codec version ${codec.version}. At least version %{SnappyCodec.MINIMUM_COMPATIBLE_VERSION} is required"
                )
            }
            return true
        } else {
            return false
        }
    }

    protected func readFully(fragment: Array<UInt8>, fragmentLength: Int64): Unit {
        if (fragmentLength == 0) {
            finishedReading = true
            return
        }
        compressed = Array<UInt8>(Int64(max(8 * 1024, fragmentLength))) {_ => 0}
        fragment.copyTo(compressed, 0, 0, fragmentLength)
        var cursor = fragmentLength
        var readBytes = 0
        while ((match (0) {
                case _ =>
                    compressed[16..compressed.size]
                    readBytes = input.read(compressed[cursor..compressed.size])
                    readBytes
            }) != 0) {
            cursor += readBytes
            if (cursor >= (compressed.size)) {
                let newBuf = Array<UInt8>((compressed.size) * 2) {_ => 0}
                compressed.copyTo(newBuf, 0, 0, compressed.size)
                compressed = newBuf
            }
        }
        finishedReading = true
        let uncompressedLength = Snappy.uncompressedLength(compressed, 0, UIntNative(cursor))
        uncompressed = Array<UInt8>(Int64(uncompressedLength)) {_ => 0}
        Snappy.uncompress(compressed, 0, UIntNative(cursor), uncompressed, 0)
        this.uncompressedCursor = 0
        this.uncompressedLimit = uncompressedLength
    }

    public func read(b: Array<UInt8>, byteOffset: Int64, byteLength: Int64): Int64 {
        var writtenBytes = 0
        while (writtenBytes < byteLength) {
            if (uncompressedCursor >= uncompressedLimit) {
                if (hasNextChunk()) {
                    continue
                } else {
                    return if (writtenBytes == 0) {
                        -1
                    } else {
                        writtenBytes
                    }
                }
            }
            let bytesToWrite = min(uncompressedLimit - uncompressedCursor, byteLength - writtenBytes)
            uncompressed.copyTo(b, uncompressedCursor, byteOffset + writtenBytes, bytesToWrite)
            writtenBytes += bytesToWrite
            uncompressedCursor += bytesToWrite
        }
        return writtenBytes
    }

    public func read(d: Array<Float32>): Int64 {
        read(d, 0, d.size);
    }

    public func read(d: Array<Float32>, off: Int64, len: Int64): Int64 {
        rawRead(d, off * 4, len * 4);
    }

    public func rawRead(array: Array<Float32>, byteOffset: Int64, byteLength: Int64): Int64 {
        var writtenBytes = 0
        while (writtenBytes < byteLength) {
            if (uncompressedCursor >= uncompressedLimit) {
                if (hasNextChunk()) {
                    continue
                } else {
                    return if (writtenBytes == 0) {
                        -1
                    } else {
                        writtenBytes
                    }
                }
            }
            let bytesToWrite = min(uncompressedLimit - uncompressedCursor, byteLength - writtenBytes)
            SnappyNative.arrayCopyF32_2(uncompressed, UIntNative(uncompressedCursor), UIntNative(bytesToWrite), array, UIntNative(byteOffset + writtenBytes))
            writtenBytes += bytesToWrite
            uncompressedCursor += bytesToWrite
        }
        return writtenBytes
    }

    public func read(d: Array<Float64>): Int64 {
        read(d, 0, d.size);
    }

    public func read(d: Array<Float64>, off: Int64, len: Int64): Int64 {
        rawRead(d, off * 8, len * 8);
    }

    public func rawRead(array: Array<Float64>, byteOffset: Int64, byteLength: Int64): Int64 {
        var writtenBytes = 0
        while (writtenBytes < byteLength) {
            if (uncompressedCursor >= uncompressedLimit) {
                if (hasNextChunk()) {
                    continue
                } else {
                    return if (writtenBytes == 0) {
                        -1
                    } else {
                        writtenBytes
                    }
                }
            }
            let bytesToWrite = min(uncompressedLimit - uncompressedCursor, byteLength - writtenBytes)
            SnappyNative.arrayCopyF64_2(uncompressed, UIntNative(uncompressedCursor), UIntNative(bytesToWrite), array, UIntNative(byteOffset + writtenBytes))
            writtenBytes += bytesToWrite
            uncompressedCursor += bytesToWrite
        }
        return writtenBytes
    }

    public func read(d: Array<Int64>): Int64 {
        read(d, 0, d.size);
    }

    public func read(d: Array<Int64>, off: Int64, len: Int64): Int64 {
        rawRead(d, off * 8, len * 8);
    }

    public func rawRead(array: Array<Int64>, byteOffset: Int64, byteLength: Int64): Int64 {
        var writtenBytes = 0
        while (writtenBytes < byteLength) {
            if (uncompressedCursor >= uncompressedLimit) {
                if (hasNextChunk()) {
                    continue
                } else {
                    return if (writtenBytes == 0) {
                        -1
                    } else {
                        writtenBytes
                    }
                }
            }
            let bytesToWrite = min(uncompressedLimit - uncompressedCursor, byteLength - writtenBytes)
            SnappyNative.arrayCopyI64_2(uncompressed, UIntNative(uncompressedCursor), UIntNative(bytesToWrite), array, UIntNative(byteOffset + writtenBytes)/8)
            writtenBytes += bytesToWrite
            uncompressedCursor += bytesToWrite
        }
        return writtenBytes
    }

    public func read(d: Array<Int32>): Int64 {
        read(d, 0, d.size);
    }

    public func read(d: Array<Int32>, off: Int64, len: Int64): Int64 {
        rawRead(d, off * 4, len * 4);
    }

    public func rawRead(array: Array<Int32>, byteOffset: Int64, byteLength: Int64): Int64 {
        var writtenBytes = 0
        while (writtenBytes < byteLength) {
            if (uncompressedCursor >= uncompressedLimit) {
                if (hasNextChunk()) {
                    continue
                } else {
                    return if (writtenBytes == 0) {
                        -1
                    } else {
                        writtenBytes
                    }
                }
            }
            let bytesToWrite = min(uncompressedLimit - uncompressedCursor, byteLength - writtenBytes)
            SnappyNative.arrayCopyI32_2(uncompressed, UIntNative(uncompressedCursor), UIntNative(bytesToWrite), array, UIntNative(byteOffset + writtenBytes))
            writtenBytes += bytesToWrite
            uncompressedCursor += bytesToWrite
        }
        return writtenBytes
    }

    public func read(d: Array<Int16>): Int64 {
        read(d, 0, d.size);
    }

    public func read(d: Array<Int16>, off: Int64, len: Int64): Int64 {
        rawRead(d, off * 2, len * 2);
    }

    public func rawRead(array: Array<Int16>, byteOffset: Int64, byteLength: Int64): Int64 {
        var writtenBytes = 0
        while (writtenBytes < byteLength) {
            if (uncompressedCursor >= uncompressedLimit) {
                if (hasNextChunk()) {
                    continue
                } else {
                    return if (writtenBytes == 0) {
                        -1
                    } else {
                        writtenBytes
                    }
                }
            }
            let bytesToWrite = min(uncompressedLimit - uncompressedCursor, byteLength - writtenBytes)
            SnappyNative.arrayCopyI16_2(uncompressed, UIntNative(uncompressedCursor), UIntNative(bytesToWrite), array, UIntNative(byteOffset + writtenBytes))
            writtenBytes += bytesToWrite
            uncompressedCursor += bytesToWrite
        }
        return writtenBytes
    }

    private func readNext(dest: Array<UInt8>, offset: Int32, len: Int32): Int32 {
        var readBytes: Int32 = 0
        while (readBytes < len) {
            let ret = Int32(input.read(dest[Int64(readBytes + offset)..Int64(len + offset)]))
            if (ret == 0) {
                finishedReading = true
                return readBytes
            }
            readBytes += ret
        }

        return Int32(readBytes)
    }

    protected func hasNextChunk(): Bool {
        if (finishedReading) {
            return false
        }
        uncompressedCursor = 0
        uncompressedLimit = 0
        var readBytes = readNext(header, 0, 4)
        if (readBytes < 4) {
            return false
        }
        let chunkSize = SnappyOutputStream.readInt(header, 0)
        if (chunkSize == SnappyCodec.MAGIC_HEADER_HEAD) {
            let remainingHeaderSize = Int32(SnappyCodec.headerSize() - 4)
            readBytes = readNext(header, 4, remainingHeaderSize)
            if (readBytes < remainingHeaderSize) {
                throw SnappyIOException(SnappyErrorCode.FAILED_TO_UNCOMPRESS,
                    "Insufficient header size in a concatenated block")
            }
            if (isValidHeader(header)) {
                return hasNextChunk()
            } else {
                return false
            }
        }
        if (chunkSize < 0) {
            throw SnappyError(SnappyErrorCode.INVALID_CHUNK_SIZE, "chunkSize is too big or negative : ${chunkSize}")
        }
        if (chunkSize > maxChunkSize) {
            throw SnappyError(
                SnappyErrorCode.FAILED_TO_UNCOMPRESS,
                "Received chunkSize ${chunkSize} is greater than max configured chunk size ${maxChunkSize}"
            )
        }
        if (compressed.isEmpty() || chunkSize > Int32(compressed.size)) {
            try {
                compressed = Array<UInt8>(Int64(chunkSize)) {_ => 0}
            } catch (e: OutOfMemoryError) {
                throw SnappyError(SnappyErrorCode.INVALID_CHUNK_SIZE, e.message)
            }
        }
        readBytes = 0
        while (readBytes < chunkSize) {
            let ret = Int32(input.read(compressed[Int64(readBytes)..Int64(chunkSize - readBytes)]))

            if (ret == 0) {
                break
            }
            readBytes += ret
        }
        if (readBytes < chunkSize) {
            throw IOException("failed to read chunk")
        }
        let uncompressedLength = Snappy.uncompressedLength(compressed, 0, UIntNative(chunkSize))
        if (uncompressed.isEmpty() || uncompressedLength > (uncompressed.size)) {
            uncompressed = Array<UInt8>(Int64(uncompressedLength)) {_ => 0}
        }
        let actualUncompressedLength = Snappy.uncompress(compressed, 0, UIntNative(chunkSize), uncompressed, 0)
        if (uncompressedLength != actualUncompressedLength) {
            throw SnappyIOException(SnappyErrorCode.INVALID_CHUNK_SIZE,
                "expected ${uncompressedLength} bytes, but decompressed chunk has ${actualUncompressedLength} bytes")
        }
        uncompressedLimit = actualUncompressedLength
        return true
    }

    public func read(): Int64 {
        if (uncompressedCursor < uncompressedLimit) {
            return Int64(uncompressed[Int64(match (0) {
                    case _ =>
                        uncompressedCursor++;
                        uncompressedCursor - 1
                })]) & 255
        } else {
            if (hasNextChunk()) {
                return read()
            } else {
                return -1
            }
        }
    }

    public func available(): Int64 {
        if (uncompressedCursor < uncompressedLimit) {
            return uncompressedLimit - uncompressedCursor
        } else {
            if (hasNextChunk()) {
                return uncompressedLimit - uncompressedCursor
            } else {
                return 0
            }
        }
    }
}
