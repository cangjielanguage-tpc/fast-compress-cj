/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

import std.io.ByteBuffer
import std.io.readToEnd
import std.io.InputStream
import std.io.OutputStream
import std.io.IOException
import std.math.*

protected const NONE_ARRAY: Array<Byte> = Array<Byte>()

public class SnappyFramedOutputStream <: OutputStream {
    public static let MAX_BLOCK_SIZE: Int32 = 64 * 1024

    public static let DEFAULT_BLOCK_SIZE: Int32 = MAX_BLOCK_SIZE

    public static let DEFAULT_MIN_COMPRESSION_RATIO = 0.85

    private let crc32 = SnappyFramed.getCRC32C()

    private let headerBuffer = Array<Byte>(8, repeat: 0)

    private let bufferPool: BufferPool

    private let blockSize: Int32

    private let buffer: ByteBuffer

    private let directInputBuffer: ByteBuffer

    private let outputBuffer: Array<Byte>

    private let minCompressionRatio: Float64

    private let out: ByteBuffer

    private var closed: Bool = false

    private var limit: Int64 = 0

    public init(out: ByteBuffer) {
        this(out, DEFAULT_BLOCK_SIZE, DEFAULT_MIN_COMPRESSION_RATIO, DefaultPoolFactory.getDefaultPool())
    }

    public init(out: ByteBuffer, bufferPool: BufferPool) {
        this(out, DEFAULT_BLOCK_SIZE, DEFAULT_MIN_COMPRESSION_RATIO, bufferPool)
    }

    public init(out: ByteBuffer, blockSize: Int32, minCompressionRatio: Float64) {
        this(out, blockSize, minCompressionRatio, DefaultPoolFactory.getDefaultPool())
    }

    public init(out: ByteBuffer, blockSize: Int32, minCompressionRatio: Float64, bufferPool: BufferPool) {
        if (minCompressionRatio <= 0.0 || minCompressionRatio > 1.0) {
            throw IllegalArgumentException("minCompressionRatio ${minCompressionRatio} must be in (0,1.0]")
        }
        if (blockSize <= 0 || blockSize > MAX_BLOCK_SIZE) {
            throw IllegalArgumentException("block size ${blockSize} must be in (0, 65536]")
        }
        this.blockSize = blockSize
        this.out = out
        this.minCompressionRatio = minCompressionRatio
        this.bufferPool = bufferPool
        buffer = bufferPool.allocateArray(blockSize)
        directInputBuffer = bufferPool.allocateArray(blockSize)
        outputBuffer = Array<Byte>(Int64(Snappy.maxCompressedLength(UIntNative(blockSize)))){ _ => 0 }
        writeHeader(out)
    }

    private func writeHeader(out: ByteBuffer): Unit {
        out.write(SnappyFramed.HEADER_BYTES)
    }

    public func isOpen(): Bool {
        return !closed
    }

    @OverflowWrapping
    public func write(b: Int32): Unit {
        if (closed) {
            throw IOException("Stream is closed")
        }
        if (buffer.length <= 0) {
            flushBuffer()
        }
        buffer.write([UInt8(b)])
    }

    public func write(input: Array<UInt8>, offset: Int64, length: Int64): Unit {
        var tempoffset = offset
        var templength = length
        if (closed) {
            throw IOException("Stream is closed")
        }

        if ((tempoffset < 0) || (tempoffset > (input.size)) || (templength < 0) || ((tempoffset + templength) > (input
            .size)) || ((tempoffset + templength) < 0)) {
            throw IndexOutOfBoundsException()
        }

        while (templength > 0) {
            if (buffer.capacity - buffer.length <= 0) {
                flushBuffer()
            }
            let toPut = min(templength, buffer.capacity - buffer.position)
            buffer.write(input[tempoffset..tempoffset + toPut])
            tempoffset += toPut
            templength -= toPut
        }
        limit = buffer.capacity
    }

    public func write(src: Array<Byte>): Unit {
        write(src, 0, src.size)
    }

    public func transferFrom(isTrue: InputStream): Int64 {
        if (closed) {
            throw IOException("Stream is closed")
        }
        if (buffer.length == 0) {
            flushBuffer()
        }

        let tempbuffer = Array<UInt8>(8 * 1024) {_ => 0}
        var read = 0
        while (true) {
            read = (isTrue.read(tempbuffer))
            if (read < 0) {
                break
            }
            buffer.write(tempbuffer[0..read])
            read += read
            if (read < 8 * 1024) {
                break
            }
        }
        return read
    }

    public func transferFrom(rbc: ByteBuffer): Int64 {
        if (closed) {
            throw IOException("stream is closed")
        }
        if (buffer.length == 0) {
            flushBuffer()
        }
        var totTransfered = rbc.length
        buffer.write(readToEnd(rbc))
        return totTransfered
    }

    public func flush(): Unit {
        if (closed) {
            throw IOException("Stream is closed")
        }
        flushBuffer()
    }

    public func close(): Unit {
        if (closed) {
            throw IOException("Stream is closed")
        }
        try {
            flush()
        } finally {
            closed = true
            bufferPool.releaseArray(buffer)
            bufferPool.releaseArray(directInputBuffer)
        }
    }

    private func flushBuffer(): Unit {
        
        if (buffer.length > 0) {
            writeCompressed(buffer)
            buffer.clear()
            // limit = Int64(blockSize)
        }
    }

    private func writeCompressed(buffer: ByteBuffer): Unit {
        let input = buffer
        let length = Int32(buffer.length)
        let crc32c = SnappyFramed.maskedCrc32c(crc32, input.bytes(), 0, length)
        directInputBuffer.clear()
        directInputBuffer.write(buffer.bytes());
        outputBuffer.fill(0)
        let compressedLength = Snappy.compress(directInputBuffer.bytes(), outputBuffer)
        if ((Float64(compressedLength) / Float64(length)) <= minCompressionRatio) {
            writeBlock(out, outputBuffer[0..compressedLength], true, crc32c)
        } else {
            writeBlock(out, buffer.bytes(), false, crc32c)
        }
    }

    @OverflowWrapping
    private func writeBlock(out: ByteBuffer, data: Array<Byte>, compressed: Bool, crc32c: Int32): Unit {
        headerBuffer.fill(0)
        headerBuffer[0] = (if (compressed) {
            UInt8(SnappyFramed.COMPRESSED_DATA_FLAG)
        } else {
            UInt8(SnappyFramed.UNCOMPRESSED_DATA_FLAG)
        })
        let headerLength = data.size + 4
        headerBuffer[1] = (UInt8(headerLength))
        headerBuffer[2] = (UInt8(headerLength >> 8))
        headerBuffer[3] = (UInt8(headerLength >> 16))
        putInt(crc32c).copyTo(headerBuffer,0 , 4, 4)
        out.write(headerBuffer)
        out.write(data)
    }
    
    @OverflowWrapping
    private func putInt(crc32c: Int32) {
        var arr = Array<Byte>(4, repeat: 0)
        arr[0] = UInt8(crc32c >> 24) // 最高位
        arr[1] = UInt8(crc32c >> 16) // 第二位
        arr[2] = UInt8(crc32c >> 8) // 第三位
        arr[3] = UInt8(crc32c)
        arr
        
    }
}
