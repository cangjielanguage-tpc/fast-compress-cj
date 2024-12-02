// DEPENDENCE: ../resource/alphabet.txt
// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import std.fs.*
import snappy4cj.*

@Test
public class BugFix24 {
    @TestCase
    public func test(): Unit {
        var buf: Array<Int64> = [-9223372036854775808,9223372036854775807,0,5,5,6,7,8,9,10]
        let byte = Array<Int64>(100) {_ => 0}
        var commpressBuf = ByteBuffer()
        let snappyout = SnappyOutputStream(commpressBuf)
        snappyout.write(buf)
        snappyout.close()
        var input = commpressBuf.bytes()
        @Assert(input.size,71)
        let snappyinput = SnappyInputStream(ByteBuffer(input))
        var leng = snappyinput.read(byte,2,1)
        @Assert(leng,8)
        @Assert(byte[0..4],[0i64, 0, -9223372036854775808, 0])
    }
}