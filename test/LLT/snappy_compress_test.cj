// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*
import charset4cj.charset.*
import charset4cj.charset.encoding.*

@Test
public class SnappyCompressTest {
    @TestCase
    public func test1(): Unit {
        let s = "codetest"
        let compressed = Snappy.compress(s, "UTF8")
        let uncompressedString = Snappy.uncompressString(compressed, "UTF8")
        @Assert(s, uncompressedString)
    }

    @TestCase
    public func test2(): Unit {
        let s = "测试"
        @AssertThrows(Snappy.compress(s,Charsets.EUCJP))
    }

    @TestCase
    public func test3(): Unit {
        let s = "测试"
        @AssertThrows(Snappy.compress(s,"EUCJP"))
    }

    @TestCase
    public func test4(): Unit {
        let s = "テースト"
        let compressed = Snappy.compress(s, "UTF8")
        let uncompressedString = Snappy.uncompressString(compressed, "UTF8")
        @Assert(s, uncompressedString)
    }

    @TestCase
    public func test5(): Unit {
        let s = "テースト"
        let compressed = Snappy.compress(s, "BIG5")
        let uncompressedString = Snappy.uncompressString(compressed, "UTF8")
        @Assert(s !=uncompressedString)
    }

    @TestCase
    public func test6(): Unit {
        let s = "テースト"
        let compressed = Snappy.compress(s, "BIG5")
        let uncompressedString = Snappy.uncompressString(compressed, "BIG5")
        @Assert(s  == uncompressedString)
    }

    @TestCase
    public func test7(): Unit {
        let s = "テースト123%^*(&^%)"
        let compressed = Snappy.compress(s, "BIG5")
        let uncompressedString = Snappy.uncompressString(compressed, Charsets.BIG5)
        @Assert(s  == uncompressedString)
    }

    @TestCase
    public func test8(): Unit {
        let s = "テASDー1CECECCSDCEスト"
        let compressed = Snappy.compress(s, Charsets.BIG5)
        let uncompressedString = Snappy.uncompressString(compressed, "BIG5")
        @Assert(s  == uncompressedString)
    }

    @TestCase
    public func test9(): Unit {
        let s = "テースト)(**&*^&*%^&$%dGUGKJgkj)"
        let compressed = Snappy.compress(s, Charsets.UTF8)
        let uncompressedString = Snappy.uncompressString(compressed, "UTF8")
        @Assert(s  == uncompressedString)
    }

    @TestCase
    public func test10(): Unit {
        let s = "テースト112312!!!!@@@@@@@"
        let compressed = Snappy.compress(s, "UTF8")
        let uncompressedString = Snappy.uncompressString(compressed, Charsets.UTF8)
        @Assert(s  == uncompressedString)
    }
}
