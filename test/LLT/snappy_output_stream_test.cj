// DEPENDENCE: ./resource/alice29.txt
// DEPENDENCE: ./resource/testdata/calgary/paper6
// EXEC: export cjHeapSize=8GB
// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import std.fs.*
import snappy4cj.*

@Test
public class SnappyOutputStreamTest {
    @TestCase
    public func test(): Unit {
        let buf = ByteBuffer()
        let sout = SnappyOutputStream(buf)
        let input = ByteBuffer(readToEnd(File("./alice29.txt", OpenOption.Open(true, false))))
        let orig = ByteBuffer()
        let tmp = Array<UInt8>(1024) {_ => 0}
        var readBytes = 0
        while ((match (0) {
                case _ =>
                    readBytes = (input.read(tmp))
                    readBytes
            }) != 0) {
            sout.write(tmp[0..readBytes])
            orig.write(tmp[0..readBytes])
        }
        sout.flush()
        orig.flush()
        let compressedSize = Int32(buf.length)
        let decompressed = ByteBuffer()
        let compressed: Array<UInt8> = buf.bytes()
        var cursor = SnappyCodec.headerSize()
        while (cursor < Int32(compressed.size)) {
            let chunkSize = readInt(compressed, cursor)
            cursor += 4
            let tmpOut = Array<UInt8>(
                Int64(Snappy.uncompressedLength(compressed, UIntNative(cursor), UIntNative(chunkSize)))) {_ => 0}
            let decompressedSize = Snappy.uncompress(compressed, UIntNative(cursor), UIntNative(chunkSize), tmpOut, 0)
            cursor += chunkSize
            decompressed.write(tmpOut)
        }
        decompressed.flush()
        @Assert(orig.length, decompressed.length)
        @Assert(orig.bytes(), decompressed.bytes())
    }

    @TestCase
    public func bufferSize(): Unit {
        let b = ByteBuffer()
        let os = SnappyOutputStream(b, 1500)
        let bytesToWrite = 5000
        let orig = Array<UInt8>(Int64(bytesToWrite)) {_ => 0}
        var i = 0
        while (i < 5000) {
            let v = UInt8(i % 128)
            orig[Int64(i)] = v
            os.write(Int32(v))
            i++
        }
        os.close()
        let isTrue = SnappyInputStream(ByteBuffer(b.bytes()))
        let buf = Array<UInt8>(Int64(bytesToWrite / 101)) {_ => 0}
        while (Int32(isTrue.read(buf)) != -1) {}
        isTrue.close()
    }

    @TestCase
    public func invalidBlockSize(): Unit {
        let exceptionThrown = false
        let b = ByteBuffer()
        @AssertThrows(SnappyOutputStream(b, 1024 * 1024 * 1024))
    }

    @TestCase
    public func smallWrites(): Unit {
        let orig = readToEnd(File("./alice29.txt", OpenOption.Open(true, false)))
        let b = ByteBuffer()
        let out = SnappyOutputStream(b)
        for (c in orig) {
            out.write(Int32(c))
        }
        out.close()
        let isTrue = SnappyInputStream(ByteBuffer(b.bytes()))
        let decompressed = Array<UInt8>(orig.size) { _ => 0 }
        let cursor = 0
        var readLen = 0
        var i = 0
        while (i < (decompressed.size) && (match (0) { case _ => readLen = isTrue.read(decompressed, i, (decompressed.size) - i); readLen }) != -1) {
            i += readLen
        }
        isTrue.close()
        @Assert(orig, decompressed)
    }

    /**
     * Compress the input array by passing it chunk-by-chunk to a SnappyOutputStream.
     *
     * @param orig the data to compress
     * @param maxChunkSize the maximum chunk size, in bytes.
     * @return the compressed bytes
     */
    private static func compressAsChunks(orig: Array<UInt8>, maxChunkSize: Int64): Array<UInt8> {
        let b = ByteBuffer()
        let out = SnappyOutputStream(b)
        var remaining = (orig.size)
        var start = 0
        while (start < (orig.size)) {
            out.write(orig, start, if (remaining < maxChunkSize) {
                remaining
            } else {
                maxChunkSize
            })
            remaining -= maxChunkSize
            start += maxChunkSize
        }
        out.close()
        return b.bytes()
    }

    @TestCase
    public func batchingOfWritesShouldNotAffectCompressedDataSize(): Unit {
        let orig = readToEnd(File("./alice29.txt", OpenOption.Open(true, false)))
        let expectedCompressedData = compressAsChunks(orig, Int64(Int32.Max))
        @Assert(91080, expectedCompressedData.size)
        let chunkSizes = [1, 100, 1023, 1024, 10000]
        for (chunkSize in chunkSizes) {
            let compressedData = compressAsChunks(orig, chunkSize)
            @Assert( expectedCompressedData.size, compressedData.size)
            @Assert(expectedCompressedData, compressedData)
        }
    }

    @TestCase
    public func closeShouldBeIdempotent(): Unit {
        let bufferAllocatorFactory = CachedBufferAllocator.getBufferAllocatorFactory()
        let BLOCK_SIZE = 4096
        let ba1 = ByteBuffer()
        let os1 = SnappyOutputStream(ba1, BLOCK_SIZE, bufferAllocatorFactory)
        os1.write(42)
        os1.close()
        let ba2 = ByteBuffer()
        let os2 = SnappyOutputStream(ba2, BLOCK_SIZE, bufferAllocatorFactory)
        os1.close()
        let ba3 = ByteBuffer()
        let os3 = SnappyOutputStream(ba3, BLOCK_SIZE, bufferAllocatorFactory)
        os2.write(2)
        os3.write(3)
        os2.close()
        os3.close()
        let in2 = SnappyInputStream(ByteBuffer(ba2.bytes()))
        @Assert(2, Int64(in2.read()))
        in2.close()
        let in3 = SnappyInputStream(ByteBuffer(ba3.bytes()))
        @Assert(3, Int64(in3.read()))
        in3.close()
    }

    @TestCase
    public func writingToClosedStreamShouldThrowIOException(): Unit {
        let b = ByteBuffer()
        let os = SnappyOutputStream(b)
        os.close()
        try {
            os.write(4)
            @Assert(false)
        } catch (e: IOException) {}
        try {
            os.write([1u8, 2, 3, 4])
            @Assert(false)
        } catch (e: IOException) {}
    }

    @TestCase
    public func flushingClosedStreamShouldThrowIOException(): Unit {
        let b = ByteBuffer()
        let os = SnappyOutputStream(b)
        os.close()
        try {
            os.flush()
            @Assert(false)
        } catch (e: IOException) {}
    }

    @TestCase
    public func longArrayCompress(): Unit {
        let l = Array<Int64>(10) { _ => 0 }
        var i = 0
        while (i < (l.size)) {
            l[Int64(i)] = Int64(i % 3 + i * 11)
            i++
        }
        let b = ByteBuffer()
        let os = SnappyOutputStream(b)
        os.write(l)
        os.close()
        let isTrue = SnappyInputStream(ByteBuffer(b.bytes()))
        let l2 = Array<Int64>(10) { _ => 0 }
        let readBytes = isTrue.read(l2)
        isTrue.close()
        @Assert(Int64(10 * 8), Int64(readBytes))
        @Assert(l, l2)
    }

    @TestCase
    public func writeDoubleArray(): Unit {
        let b = ByteBuffer()
        let os = SnappyOutputStream(b)
        let orig: Array<Float64> = [1.0, 2.0, 1.4, 0.00343430014, -4.4, 4.0E-20]
        os.write(orig)
        os.close()
        println(b.bytes().size)
        let isTrue = SnappyInputStream(ByteBuffer(b.bytes()))
        let uncompressed = Array<Float64>(orig.size) { _ => 0.0 }
        isTrue.read(uncompressed)
        isTrue.close()
        @Assert(orig, uncompressed)
    }

    @TestCase
    public func writeFloatArray(): Unit {
        let b = ByteBuffer()
        let os = SnappyOutputStream(b)
        let orig: Array<Float32> = [1.0, 2.0, 1.4, 0.0034343002, -4.4, 4.0E-20]
        os.write(orig)
        os.close()
        let isTrue = SnappyInputStream(ByteBuffer(b.bytes()))
        let uncompressed = Array<Float32>(orig.size) { _ => 0.0 }
        isTrue.read(uncompressed)
        isTrue.close()
        @Assert(orig, uncompressed)
    }

    @TestCase
    public func writeIntArray(): Unit {
        let b = ByteBuffer()
        let os = SnappyOutputStream(b)
        let orig: Array<Int32> = [0, -1, -34, 43, 234, 34324, -234]
        os.write(orig)
        os.close()
        let isTrue = SnappyInputStream(ByteBuffer(b.bytes()))
        let uncompressed = Array<Int32>(orig.size) { _ => 0 }
        isTrue.read(uncompressed)
        isTrue.close()
        @Assert(orig, uncompressed)
    }

    @TestCase
    public func writeShortArray(): Unit {
        let b = ByteBuffer()
        let os = SnappyOutputStream(b)
        let orig: Array<Int16> = [0i16, -1i16, -34i16, 43i16, 234i16, 324i16, -234i16]
        os.write(orig)
        os.close()
        let isTrue = SnappyInputStream(ByteBuffer(b.bytes()))
        let uncompressed = Array<Int16>(orig.size) { _ => 0 }
        isTrue.read(uncompressed)
        isTrue.close()
        @Assert(orig, uncompressed)
    }

    @OverflowWrapping
    static func readInt(buffer: Array<UInt8>, pos: Int32): Int32 {
        let b1 = (Int32(buffer[Int64(pos)] & 255) << 24)
        let b2 = (Int32(buffer[Int64(pos) + 1] & 255) << 16)
        let b3 = (Int32(buffer[Int64(pos) + 2] & 255) << 8)
        let b4 = Int32(buffer[Int64(pos) + 3]) & 255
        return (b1 | b2 | b3 | b4)
    }
}
