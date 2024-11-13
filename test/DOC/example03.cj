// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class Example03 {
    @TestCase
    public func Example03Test(): Unit {
        var original = "TESTDATAaaaaaaaaaaaabbbbbbbaaaaaa".toArray();
        var compressed = compress(original);
        var uncompressed = uncompress(compressed);
        @Assert(uncompressed, original)
    }

    protected func compress(original: Array<Byte>): Array<Byte> {
        var out = ByteBuffer();
        var snappyOut = SnappyFramedOutputStream(out);
        snappyOut.write(original);
        snappyOut.close();
        return out.bytes();
    }

    protected func uncompress(compressed: Array<Byte>): Array<Byte> {
        return toByteArray(SnappyFramedInputStream(ByteBuffer(compressed), true)
        );
    }

    private static func toByteArray(createInputStream: InputStream): Array<Byte> {
        let baos = ByteBuffer(64 * 1024);

        let buffer = Array<UInt8>(8 * 1024) {_ => 0}
        var read = 0
        while (true) {
            read = (createInputStream.read(buffer))
            if (read < 0) {
                break
            }
            baos.write(buffer[0..read])
            if (read < 8 * 1024) {
                break
            }
        }
        return baos.bytes();
    }
}
