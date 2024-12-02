// DEPENDENCE: ../resource/alphabet.txt
// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import std.fs.*
import snappy4cj.*

@Test
public class BugFix17 {
    @TestCase
    public func test(): Unit {
        let andi: Array<Byte> = Array<UInt8>(10) {_ => 0}
        let buf= File.readFrom("./alphabet.txt")
        let output = Snappy.rawCompress(buf,UIntNative(buf.size))
        Snappy.uncompress(output)
        Snappy.rawUncompress(output,0,UIntNative(output.size),andi,0)
        @Assert(andi,buf[0..10])
    }
}