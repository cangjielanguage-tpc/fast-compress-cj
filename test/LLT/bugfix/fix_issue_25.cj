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
        var commpressBuf = ByteBuffer()
        let snappyout = SnappyOutputStream(commpressBuf)
        snappyout.write(-2147483648)
        snappyout.close()
    }
}