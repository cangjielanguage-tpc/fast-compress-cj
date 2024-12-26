// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class BugFix15 {
    @TestCase
    public func test(): Unit {
        let m = ""
        let compressed= Snappy.compress(m.toRuneArray())
        let res = Snappy.uncompressCharArray(compressed)
        @Assert(res,m.toRuneArray())
    }
}