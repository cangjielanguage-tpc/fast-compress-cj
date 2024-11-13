// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*
import charset4cj.charset.*
import charset4cj.charset.encoding.*

@Test
public class SnappyUncompressTest {
    @TestCase
    public func test1(): Unit {
        let s: Array<UInt8> = [88, 6, 5, 44, 5, 63, 54, 221, 36]
        let compressed = Snappy.compress(s)
        let uncompressed = Snappy.uncompress(compressed)
        @Assert(s, uncompressed)
    }

    @TestCase
    public func test2(): Unit {
        let s: Array<UInt8> = [88, 6, 5, 44, 5, 63, 54, 221, 36, 88, 6, 5, 44, 5, 63, 54, 221, 36]
        let compressed = Snappy.compress(s)
        let uncompressed = Snappy.uncompress(compressed)
        @Assert(s, uncompressed)
    }

    @TestCase
    public func test3(): Unit {
        let s: Array<UInt8> = [0]
        let compressed = Snappy.compress(s)
        let uncompressed = Snappy.uncompress(compressed)
        @Assert(s, uncompressed)
    }

    @TestCase
    public func test4(): Unit {
        let s: Array<UInt8> = [0, 0, 0]
        let compressed = Snappy.compress(s)
        let uncompressed = Snappy.uncompress(compressed)
        @Assert(s, uncompressed)
    }

    @TestCase
    public func test5(): Unit {
        let s: Array<UInt8> = [255]
        let compressed = Snappy.compress(s)
        let uncompressed = Snappy.uncompress(compressed)
        @Assert(s, uncompressed)
    }

    @TestCase
    public func test6(): Unit {
        let s: Array<UInt8> = [255, 255, 255]
        let compressed = Snappy.compress(s)
        let uncompressed = Snappy.uncompress(compressed)
        @Assert(s, uncompressed)
    }

    @TestCase
    public func test7(): Unit {
        let s: Array<UInt8> = [0, 0, 0, 255, 255, 255]
        let compressed = Snappy.compress(s)
        let uncompressed = Snappy.uncompress(compressed)
        @Assert(s, uncompressed)
    }

    @TestCase
    public func test8(): Unit {
        let s: Array<UInt8> = [255, 255, 255, 0, 0, 0]
        let compressed = Snappy.compress(s)
        let uncompressed = Snappy.uncompress(compressed)
        @Assert(s, uncompressed)
    }

    @TestCase
    public func test9(): Unit {
        let s: Array<UInt8> = []
        let compressed = Snappy.compress(s)
        let uncompressed = Snappy.uncompress(compressed)
        @Assert(s, uncompressed)
    }

    @TestCase
    public func test10(): Unit {
        let s: Array<UInt8> = Array<UInt8>(10000) {_ => 255}
        let compressed = Snappy.compress(s)
        let uncompressed = Snappy.uncompress(compressed)
        @Assert(s, uncompressed)
    }

    @TestCase
    public func test11(): Unit {
        let s: Array<UInt8> = Array<UInt8>(10000) {_ => 0}
        let compressed = Snappy.compress(s)
        let uncompressed = Snappy.uncompress(compressed)
        @Assert(s, uncompressed)
    }

    @TestCase
    public func test12(): Unit {
        let s: Array<UInt8> = Array<UInt8>(10000000) {_ => 255}
        let compressed = Snappy.compress(s)
        let uncompressed = Snappy.uncompress(compressed)
        @Assert(s, uncompressed)
    }
}
