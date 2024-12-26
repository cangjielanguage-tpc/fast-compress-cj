// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class BugFix14 {
    @TestCase
    public func test(): Unit {
        let m = "你好，cangjie???%$,123"
        let buf: Array<UInt8> = m.toArray()
        let output = Array<UInt8>(4) {_ => 0}
        let compressed= Snappy.compress(m.toRuneArray())
        let res = Snappy.uncompressCharArray(compressed)
        @Assert(res,m.toRuneArray())
    }
}