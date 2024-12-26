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
        let m = "你好，cangjie???%$,123"
        let compressed= Snappy.compress(m)
        let res = Snappy.uncompressString(compressed,0,UIntNative(compressed.size),"GBK")
        println(res)
        // @Assert(res,m.toRuneArray())
    }
}