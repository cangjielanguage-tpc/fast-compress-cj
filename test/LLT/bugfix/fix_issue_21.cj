// DEPENDENCE: ../resource/alphabet.txt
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
        let buf: Array<Float64> = [1.0000,-9223372036954775808.0,9223372036854775807.0]
        var commpressBuf = ByteBuffer()
        let snappyout = SnappyOutputStream(commpressBuf,10)
        @AssertThrows(snappyout.write(buf,1,10))
        snappyout.close()
    }
}