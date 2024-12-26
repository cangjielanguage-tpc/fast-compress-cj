// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class BugFix29 {
    @TestCase
    public func test(): Unit {
        var buf:Array<Int64> = [-9223372036854775808,9223372036854775807,0,5,5,6,7,8,9,10]
    let byte = Array<Float32>(100) {_ => 0.0}
    let compressedBuf = ByteBuffer()
    let snappyOut = SnappyOutputStream(compressedBuf)
    snappyOut.write(buf)
    snappyOut.close()  
    var input=compressedBuf.bytes()
    @Assert(input.size,71) 
    let snappyinput = SnappyInputStream(ByteBuffer(input))
    var leng=snappyinput.read(byte)
    }
}