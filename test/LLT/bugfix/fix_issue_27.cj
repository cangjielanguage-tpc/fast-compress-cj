// DEPENDENCE: ../resource/HEVC_480.ts
// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import std.fs.*
import snappy4cj.*

@Test
public class BugFix21 {
    @TestCase
    public func test(): Unit {
        var buf = File.readFrom("./HEVC_480.ts")
        var buf1: Array<Byte> = Array<UInt8>(buf.size) {_ => 0}
        let compressedBuf = ByteBuffer()
        let snappyOut = SnappyFramedOutputStream(compressedBuf)
        @Assert(snappyOut.isOpen(),true)
        snappyOut.write(buf)
        snappyOut.close()
        var input = compressedBuf.bytes()
        @Assert(input.size,3806132)
        let snappyinput = SnappyFramedInputStream(ByteBuffer(input))
        snappyinput.read(buf1)
        @Assert(buf1.size,3929952)
        @Assert(buf1[..65535],buf[..65535])
        snappyinput.read(buf1)
        @Assert(buf1[..65536],buf[65536..65535+65537])
    }
}
