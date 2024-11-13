// DEPENDENCE: ./resource/alice29.txt
// DEPENDENCE: ./resource/testdata/calgary/paper6
// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import std.fs.*
import snappy4cj.*

@Test
public class SnappyInputStreamTest {
    public static func readFully(input: InputStream): Array<UInt8> {
        try {
            let out = ByteBuffer()
            let buf = Array<UInt8>(4096) {_ => 0}
            var readBytes = 0
            while ((match (0) {
                    case _ =>
                        readBytes = (input.read(buf))
                        readBytes
                }) > 0) {
                out.write(buf[0..readBytes])
            }
            return out.bytes()
        } finally {
        }
    }

    public static func byteWiseReadFully(input: InputStream): Array<UInt8> {
        let out = ByteBuffer()
        let buf = Array<UInt8>(4096) {_ => 0}
        var readData = 0
        while ((match (0) {
                case _ =>
                    readData = input.read(buf)
                    readData
            }) > 0) {
            out.write(buf[0..readData])
        }
        out.flush()
        return out.bytes()
    }

    @TestCase
    public func read(): Unit {
        let compressedBuf = ByteBuffer()
        let snappyOut = SnappyOutputStream(compressedBuf)
        let orig = readToEnd(File("./alice29.txt", OpenOption.Open(true, false)))
        snappyOut.write(orig)
        snappyOut.close()
        let compressed: Array<UInt8> = compressedBuf.bytes()
        let input = SnappyInputStream(ByteBuffer(compressed))
        let uncompressed = readFully(input)
        @Assert(orig.size, uncompressed.size)
        @Assert(orig, uncompressed)
    }

    @TestCase
    public func readBlockCompressedData(): Unit {
        let orig = readToEnd(File("./alice29.txt", OpenOption.Open(true, false)))
        let compressed = Snappy.compress(orig)
        let input = SnappyInputStream(ByteBuffer(compressed))
        let uncompressed = readFully(input)
        @Assert(orig.size, uncompressed.size)
        @Assert(orig, uncompressed)
    }

    @TestCase
    public func biteWiseRead(): Unit {
        let orig = readToEnd(File("./paper6", OpenOption.Open(true, false)))
        let compressed = Snappy.compress(orig)
        let input = SnappyInputStream(ByteBuffer(compressed))
        let uncompressed = byteWiseReadFully(input)
        @Assert(orig.size, uncompressed.size)
        @Assert(orig, uncompressed)
    }

    @TestCase
    public func available(): Unit {
        let orig = readToEnd(File("./paper6", OpenOption.Open(true, false)))

        let compressed = Snappy.compress(orig)
        let input = SnappyInputStream(ByteBuffer(compressed))
        let buf = Array<UInt8>(4) {_ => 0}
        var readBytes = 0
        while ((match (0) {
                case _ =>
                    readBytes = (input.read(buf))
                    readBytes
            }) != -1) {
            @Assert(input.available() >= 0)
        }
        @Assert(input.available() == 0)
        input.close()
    }

    @TestCase
    public func emptyStream(): Unit {
        try {
            let input = SnappyInputStream(ByteBuffer(Array<UInt8>(0) { _ => 0 }))
            let uncompressed = readFully(input)
            @Assert(0, uncompressed.size)
            @Assert(false)
        } catch (e: SnappyIOException) {
            @Assert(SnappyErrorCode.EMPTY_INPUT, e.getErrorCode())
        }
    }

    public static func compressResource(resourcePath: String): Array<UInt8> {
        let compressedBuf = ByteBuffer()
        let snappyOut = SnappyOutputStream(compressedBuf)
        let orig = readToEnd(File(resourcePath, OpenOption.Open(true, false)))
        snappyOut.write(orig)
        snappyOut.close()
        return compressedBuf.bytes()
    }

    @TestCase
    public func chunkRead(): Unit {
        let chunk1 = compressResource("alice29.txt")
        let chunk2 = compressResource("paper6")
        let concatenated = Array<UInt8>(Int64(Int32(chunk1.size) + Int32(chunk2.size))) { _ => 0 }
        chunk1.copyTo(concatenated,0,0,chunk1.size)
        chunk2.copyTo(concatenated,0,chunk1.size,chunk2.size)
        let input = SnappyInputStream(ByteBuffer(concatenated))
        let uncompressed = readFully(input)
        let orig1 = readToEnd(File("alice29.txt", OpenOption.Open(true, false)))
        let orig2 = readToEnd(File("./paper6", OpenOption.Open(true, false)))
        @Assert(Int64(Int32(orig1.size) + Int32(orig2.size)), uncompressed.size)
        let uncompressed1 = Array<UInt8>(orig1.size) { _ => 0 }
        let uncompressed2 = Array<UInt8>(orig2.size) { _ => 0 }
        uncompressed.copyTo(uncompressed1,0,0,orig1.size)
        uncompressed.copyTo(uncompressed2,orig1.size,0,orig2.size)
        @Assert(orig1, uncompressed1)
        @Assert(orig2, uncompressed2)
    }

    @TestCase
    public func readSnappyCompressResult(): Unit {
        let orig = readToEnd(File("./alice29.txt", OpenOption.Open(true, false)))
        let compressed = Snappy.compress(orig)
        let input = SnappyInputStream(ByteBuffer(compressed))
        let uncompressed = readFully(input)
        @Assert(orig, uncompressed)
    }

    @TestCase
    public func checkMagicHeader(): Unit {
        let b = ByteBuffer()
        b.write([130])
        b.write([1])
        let data = ByteBuffer()
        var i = 0
        while (i < 130) {
            data.write([65])
            i++
        }
        let dataMoreThan8Len: Array<UInt8> = data.bytes()
        b.write([60 << 2])
        b.write([UInt8(dataMoreThan8Len.size - 1)])
        b.write(dataMoreThan8Len)
        let compressed: Array<UInt8> = b.bytes()
        @Assert(dataMoreThan8Len, Snappy.uncompress(compressed))
        let input = SnappyInputStream(ByteBuffer(b.bytes()))
        let uncompressed = readFully(input)
        @Assert(dataMoreThan8Len, uncompressed)
    }
}
