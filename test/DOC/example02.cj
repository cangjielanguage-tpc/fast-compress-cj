// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class Example02 {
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

    @TestCase
    public func Example02Test(): Unit {
        let compressedBuf = ByteBuffer()
        let snappyOut = SnappyOutputStream(compressedBuf)
        let m = "snappy test STREAM"
        let orig = m.toArray()
        snappyOut.write(orig)
        snappyOut.close()
        let compressed: Array<UInt8> = compressedBuf.bytes()
        let input = SnappyInputStream(ByteBuffer(compressed))
        let uncompressed = readFully(input)
        @Assert(orig.size, uncompressed.size)
        @Assert(orig, uncompressed)
    }
}
