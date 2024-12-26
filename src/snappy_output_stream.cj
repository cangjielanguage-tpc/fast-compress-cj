/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

import std.io.OutputStream
import std.io.IOException
import std.math.*

public open class SnappyOutputStream <: OutputStream {
    public static let MAX_BLOCK_SIZE = 512 * 1024 * 1024

    static let MIN_BLOCK_SIZE = 1 * 1024

    static let DEFAULT_BLOCK_SIZE: Int64 = 32 * 1024

    protected let out: OutputStream

    private let blockSize: Int64

    private let inputBufferAllocator: BufferAllocator

    private let outputBufferAllocator: BufferAllocator

    protected var inputBuffer: Array<UInt8>

    protected var outputBuffer: Array<UInt8>

    private var inputCursor = 0

    private var outputCursor = 0

    private var headerWritten: Bool = false

    private var closed: Bool = false

    public init(out: OutputStream) {
        this(out, DEFAULT_BLOCK_SIZE)
    }

    public init(out: OutputStream, blockSize: Int64) {
        this(out, blockSize, CachedBufferAllocator.getBufferAllocatorFactory())
    }

    public init(out: OutputStream, blockSize: Int64, bufferAllocatorFactory: BufferAllocatorFactory) {
        this.out = out
        if (blockSize < 0) {
            throw IllegalArgumentException("blockSize shoudle bigger than 0")
        }
        this.blockSize = max(MIN_BLOCK_SIZE, blockSize)
        if (this.blockSize > MAX_BLOCK_SIZE) {
            throw IllegalArgumentException("Provided chunk size ${this.blockSize} larger than max ${MAX_BLOCK_SIZE}")
        }
        let inputSize = blockSize
        let outputSize = Int64(SnappyCodec.HEADER_SIZE) + 4 + Snappy.maxCompressedLength(UIntNative(blockSize))
        this.inputBufferAllocator = bufferAllocatorFactory.getBufferAllocator(inputSize)
        this.outputBufferAllocator = bufferAllocatorFactory.getBufferAllocator(outputSize)
        inputBuffer = inputBufferAllocator.allocate(inputSize)
        outputBuffer = outputBufferAllocator.allocate(outputSize)
    }

    public func write(b: Array<UInt8>): Unit {
        write(b, 0, b.size)
    }

    public func write(b: Array<UInt8>, byteOffset: Int64, byteLength: Int64): Unit {
        if (closed) {
            throw IOException("Stream is closed")
        }
        if ((byteOffset + byteLength) > b.size) {
            throw IllegalArgumentException("write length bigger than source array length")
        }
        var cursor = 0
        while (cursor < byteLength) {
            let readLen = min(byteLength - cursor, blockSize - inputCursor)
            if (readLen > 0) {
                b.copyTo(inputBuffer, Int64(byteOffset + cursor), Int64(inputCursor), Int64(readLen))
                inputCursor += readLen
            }
            if (inputCursor < blockSize) {
                return
            }
            compressInput()
            cursor += readLen
        }
    }

    private func hasSufficientOutputBufferFor(inputSize: Int64): Bool {
        let maxCompressedSize = Snappy.maxCompressedLength(UIntNative(inputSize))
        return maxCompressedSize < Int64(outputBuffer.size) - outputCursor - 4
    }

    public func write(d: Array<Float64>): Unit {
        write(d, 0, d.size);
    }

    public func write(d: Array<Float64>, off: Int64, len: Int64): Unit {
        rawWrite(d, off * 8, len * 8);
    }

    func rawWrite(array: Array<Float64>, byteOffset: Int64, byteLength: Int64): Unit {
        if (closed) {
            throw IOException("Stream is closed")
        }
        if ((byteOffset / 8 + byteLength / 8) > array.size) {
            throw IllegalArgumentException("write length bigger than source array length")
        }
        var cursor: Int64 = 0
        while (cursor < byteLength) {
            let readLen = min(byteLength - cursor, Int64(blockSize - inputCursor))
            if (readLen > 0) {
                if (byteOffset + cursor < 0) {
                    throw IndexOutOfBoundsException("Array negative index access")
                }
                SnappyNative.arrayCopyF64(array, UIntNative(byteOffset + cursor), UIntNative(readLen), inputBuffer,
                    UIntNative(inputCursor))
                inputCursor += Int64(readLen)
            }
            if (inputCursor < blockSize) {
                return
            }
            compressInput()
            cursor += readLen
        }
    }

    public func write(d: Array<Float32>): Unit {
        write(d, 0, d.size);
    }

    public func write(d: Array<Float32>, off: Int64, len: Int64): Unit {
        rawWrite(d, off * 4, len * 4);
    }

    func rawWrite(array: Array<Float32>, byteOffset: Int64, byteLength: Int64): Unit {
        if (closed) {
            throw IOException("Stream is closed")
        }
        if ((byteOffset / 4 + byteLength / 4) > array.size) {
            throw IllegalArgumentException("write length bigger than source array length")
        }
        var cursor: Int64 = 0
        while (cursor < byteLength) {
            let readLen = min(byteLength - cursor, Int64(blockSize - inputCursor))
            if (readLen > 0) {
                if (byteOffset + cursor < 0) {
                    throw IndexOutOfBoundsException("Array negative index access")
                }
                SnappyNative.arrayCopyF32(array, UIntNative(byteOffset + cursor), UIntNative(readLen), inputBuffer,
                    UIntNative(inputCursor))
                inputCursor += Int64(readLen)
            }
            if (inputCursor < blockSize) {
                return
            }
            compressInput()
            cursor += readLen
        }
    }

    public func write(d: Array<Int64>): Unit {
        write(d, 0, d.size);
    }

    public func write(d: Array<Int64>, off: Int64, len: Int64): Unit {
        rawWrite(d, off * 8, len * 8);
    }

    func rawWrite(array: Array<Int64>, byteOffset: Int64, byteLength: Int64): Unit {
        if (closed) {
            throw IOException("Stream is closed")
        }
        if ((byteOffset / 8 + byteLength / 8) > array.size) {
            throw IllegalArgumentException("write length bigger than source array length")
        }
        var cursor: Int64 = 0
        while (cursor < byteLength) {
            let readLen = min(byteLength - cursor, Int64(blockSize - inputCursor))
            if (readLen > 0) {
                if (byteOffset + cursor < 0) {
                    throw IndexOutOfBoundsException("Array negative index access")
                }
                SnappyNative.arrayCopyI64(array, UIntNative(byteOffset + cursor), UIntNative(readLen), inputBuffer,
                    UIntNative(inputCursor))
                inputCursor += Int64(readLen)
            }
            if (inputCursor < blockSize) {
                return
            }
            compressInput()
            cursor += readLen
        }
    }

    public func write(d: Array<Int32>): Unit {
        write(d, 0, d.size);
    }

    public func write(d: Array<Int32>, off: Int64, len: Int64): Unit {
        rawWrite(d, off * 4, len * 4);
    }

    func rawWrite(array: Array<Int32>, byteOffset: Int64, byteLength: Int64): Unit {
        if (closed) {
            throw IOException("Stream is closed")
        }
        if ((byteOffset / 4 + byteLength / 4) > array.size) {
            throw IllegalArgumentException("write length bigger than source array length")
        }
        var cursor: Int64 = 0
        while (cursor < byteLength) {
            let readLen = min(byteLength - cursor, Int64(blockSize - inputCursor))
            if (readLen > 0) {
                if (byteOffset + cursor < 0) {
                    throw IndexOutOfBoundsException("Array negative index access")
                }
                SnappyNative.arrayCopyI32(array, UIntNative(byteOffset + cursor), UIntNative(readLen), inputBuffer,
                    UIntNative(inputCursor))
                inputCursor += Int64(readLen)
            }
            if (inputCursor < blockSize) {
                return
            }
            compressInput()
            cursor += readLen
        }
    }

    public func write(d: Array<Int16>): Unit {
        write(d, 0, d.size);
    }

    public func write(d: Array<Int16>, off: Int64, len: Int64): Unit {
        rawWrite(d, off * 2, len * 2);
    }

    func rawWrite(array: Array<Int16>, byteOffset: Int64, byteLength: Int64): Unit {
        if (closed) {
            throw IOException("Stream is closed")
        }
        if ((byteOffset / 2 + byteLength / 2) > array.size) {
            throw IllegalArgumentException("write length bigger than source array length")
        }
        var cursor: Int64 = 0
        while (cursor < byteLength) {
            let readLen = min(byteLength - cursor, Int64(blockSize - inputCursor))
            if (readLen > 0) {
                if (byteOffset + cursor < 0) {
                    throw IndexOutOfBoundsException("Array negative index access")
                }
                SnappyNative.arrayCopyI16(array, UIntNative(byteOffset + cursor), UIntNative(readLen), inputBuffer,
                    UIntNative(inputCursor))
                inputCursor += Int64(readLen)
            }
            if (inputCursor < blockSize) {
                return
            }
            compressInput()
            cursor += readLen
        }
    }

    @OverflowWrapping
    public func write(b: Int32): Unit {
        if (closed) {
            throw IOException("Stream is closed")
        }
        if (inputCursor >= (inputBuffer.size)) {
            compressInput()
        }
        inputBuffer[Int64(match (0) {
                case _ =>
                    inputCursor++;
                    inputCursor - 1
            })] = UInt8(b)
    }

    public func flush(): Unit {
        if (closed) {
            throw IOException("Stream is closed")
        }
        compressInput()
        dumpOutput()
        out.flush()
    }

    static func writeInt(dst: Array<UInt8>, offset: Int64, v: Int64): Unit {
        dst[(offset)] = UInt8(((v >> 24)) & 255)
        dst[(offset + 1)] = UInt8(((v >> 16)) & 255)
        dst[(offset + 2)] = UInt8(((v >> 8)) & 255)
        dst[(offset + 3)] = UInt8(((v >> 0)) & 255)
    }

    @OverflowWrapping
    static func readInt(buffer: Array<UInt8>, pos: Int32): Int32 {
        let b1 = (Int32(buffer[Int64(pos)] & 255) << 24)
        let b2 = (Int32(buffer[Int64(pos) + 1] & 255) << 16)
        let b3 = (Int32(buffer[Int64(pos) + 2] & 255) << 8)
        let b4 = Int32(buffer[Int64(pos) + 3]) & 255
        return (b1 | b2 | b3 | b4)
    }

    func dumpOutput(): Unit {
        if (outputCursor > 0) {
            out.write(outputBuffer[0..outputCursor])
            outputCursor = 0
        }
    }

    protected open func compressInput(): Unit {
        if (!headerWritten) {
            outputCursor = Int64(writeHeader())
            headerWritten = true
        }
        if (inputCursor <= 0) {
            return
        }
        if (!hasSufficientOutputBufferFor(inputCursor)) {
            dumpOutput()
        }
        writeBlockPreemble()

        let compressedSize = Snappy.compress(inputBuffer, 0, UIntNative(inputCursor), outputBuffer,
            UIntNative(outputCursor + 4))
        writeInt(outputBuffer, outputCursor, compressedSize)
        outputCursor += 4 + compressedSize
        inputCursor = 0
    }

    protected open func writeHeader(): Int32 {
        return SnappyCodec.currentHeader.writeHeader(outputBuffer, 0)
    }

    protected open func writeBlockPreemble(): Unit {}

    protected open func writeCurrentDataSize(): Unit {
        writeInt(outputBuffer, outputCursor, inputCursor)
        outputCursor += 4
    }

    public open func close(): Unit {
        if (closed) {
            return
        }
        try {
            flush()
        } finally {
            closed = true
            inputBufferAllocator.release(inputBuffer)
            outputBufferAllocator.release(outputBuffer)
            inputBuffer = NONE_ARRAY
            outputBuffer = NONE_ARRAY
        }
    }
}
