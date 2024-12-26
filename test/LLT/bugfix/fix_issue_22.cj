// DEPENDENCE: ../resource/alphabet.txt
// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import std.fs.*
import snappy4cj.*

@Test
public class BugFix22 {
    @TestCase
    public func test(): Unit {
        let buf: Array<Float32> =[0.0]
        let byte = Array<Int64>(10) {_ => 0}
        let byte1 = Array<Int64>(8) {_ => 0}
        var commpressBuf = ByteBuffer()
        let snappyout = SnappyOutputStream(commpressBuf)
        snappyout.write(buf)
        snappyout.close()
        var inpu=commpressBuf.bytes()
        @Assert(inpu.size,26)
        var snapptinput = SnappyInputStream(ByteBuffer(inpu))
        var len = snapptinput.read(byte)
        @Assert(len,4)
    }
}