// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class Example01 {
    @TestCase
    public func Example01Test(): Unit {
        let m = "snappy test"
        let input: Array<UInt8> = m.toArray()
        let output = Snappy.rawCompress(input, UIntNative(input.size))
        let uncompressed = Snappy.uncompress(output)
        let m2 = String.fromUtf8(uncompressed)
        @Assert(m, m2)
    }
}
