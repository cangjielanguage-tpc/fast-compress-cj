// DEPENDENCE: ../resource/alphabet.txt
// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import std.fs.*
import snappy4cj.*

@Test
public class BugFix19 {
    @TestCase
    public func test(): Unit {
        let andi: Array<Byte> = Array<UInt8>(10) {_ => 0}
        let buf= File.readFrom("./alphabet.txt")
        @AssertThrows(SnappyOutputStream(ByteBuffer(andi), -11000))
    }
}