// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class BugFix11 {
    @TestCase
    public func test(): Unit {
        let m = "aa"
        let buf: Array<UInt8> = m.toArray()
        let output = Array<UInt8>(4) {_ => 0}
        let compressedSize = Snappy.compress(buf, 0, 2, output, 1)
        @Assert(output,[0u8,2,4,97])
    }
}