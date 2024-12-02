// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class BugFix30 {
    @TestCase
    public func test(): Unit {
        var string: String = "你好，cangjie???%$,123"
        var buf: Array<Byte> = [19, 72, 228, 189, 160, 229, 165, 189, 239, 188, 140, 99, 97, 110, 103, 106, 105, 101,
            63, 63, 63]
        println(string.toRuneArray())
        let output = Snappy.rawCompress(string.toRuneArray(), UIntNative(string.toRuneArray().size))
        println(output)
        var res = Snappy.uncompressCharArray(output)
        @Assert(res,string.toRuneArray())
    }
}
