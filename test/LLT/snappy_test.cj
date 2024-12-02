// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class SnappyTest {
    @TestCase
    public func getVersion(): Unit {
        let version = Snappy.getNativeLibraryVersion()
        @Assert(version, "1.1.10")
    }

    @TestCase
    public func directBuffer(): Unit {
        let s = StringBuilder()
        var i = 0
        while (i < 20) {
            s.append("Hello world!")
            i++
        }
        let origStr: String = s.toString()
        let orig: Array<UInt8> = origStr.toArray()
        let BUFFER_SIZE = Int32(orig.size)
        let src = orig
        let maxCompressedLen = Snappy.maxCompressedLength(UIntNative(src.size))
        let compressed = Array<Byte>(maxCompressedLen, repeat: 0)
        let compressedSize = Snappy.compress(src, compressed)
        @Assert(Snappy.isValidCompressedBuffer(compressed[0..compressedSize]))

        let uncompressedLen = Snappy.uncompressedLength(compressed[0..compressedSize])
        let extract = Array<Byte>(uncompressedLen, repeat: 0)
        let uncompressedLen2 = Snappy.uncompress(compressed[0..compressedSize], extract)

        let decompressed = String.fromUtf8(extract)
        @Assert(origStr, decompressed)
    }

    @TestCase
    public func byteArrayCompress(): Unit {
        let m = "ACCAGGGGGGGGGGGGGGGGGGGGATAGATATTTCCC .GAGATATTTTATATAAAAAAA"
        let input: Array<UInt8> = m.toArray()
        let output = Array<UInt8>(Int64(Snappy.maxCompressedLength(UIntNative(input.size)))) {_ => 0}
        let compressedSize = Snappy.compress(input, 0, UIntNative(input.size), output, 0)
        let uncompressed = Array<UInt8>(input.size) {_ => 0}
        @Assert(Snappy.isValidCompressedBuffer(output, 0, UIntNative(compressedSize)))
        let uncompressedSize = Snappy.uncompress(output, 0, UIntNative(compressedSize), uncompressed, 0)
        let m2 = String.fromUtf8(uncompressed)
        @Assert(m, m2)
    }

    @TestCase
    public func rangeCheck(): Unit {
        let m = "ACCAGGGGGGGGGGGGGGGGGGGGATAGATATTTCCCGAGATATTTTATATAAAAAAA"
        let input: Array<UInt8> = m.toArray()
        let output = Array<UInt8>(Int64(Snappy.maxCompressedLength(UIntNative(input.size)))) {_ => 0}
        let compressedSize = Snappy.compress(input, 0, UIntNative(input.size), output, 0)
        @Assert(Snappy.isValidCompressedBuffer(output, 0, UIntNative(compressedSize)))
        @Assert(!Snappy.isValidCompressedBuffer(output, 0, UIntNative(compressedSize + 1)))
        @Assert(!Snappy.isValidCompressedBuffer(output, 1, UIntNative(compressedSize)))
    }

    @TestCase
    public func highLevelAPI(): Unit {
        let m = "Hello! 01234 ACGDSFSDFJ World. FDSDF02394234 fdsfda03924"
        let input: Array<UInt8> = m.toArray()
        let output = Snappy.compress(input)
        let uncompressed = Snappy.uncompress(output)
        let m2 = String.fromUtf8(uncompressed)
        @Assert(m, m2)
    }

    @TestCase
    public func lowLevelAPI(): Unit {
        let m = "Hello! 01234 ACGDSFSDFJ World. FDSDF02394234 fdsfda03924"
        let input: Array<UInt8> = m.toArray()
        let output = Snappy.rawCompress(input, UIntNative(input.size))
        let uncompressed = Snappy.uncompress(output)
        let m2 = String.fromUtf8(uncompressed)
        @Assert(m, m2)
    }

    @TestCase
    public func simpleUsage(): Unit {
        let input = "Hello snappy-java! Snappy-java is a JNI-based wrapper for using Snappy from Google (written in C++), a fast compresser/decompresser."
        let compressed = Snappy.compress(input.toArray()) // "UTF-8"))
        let uncompressed = Snappy.uncompress(compressed)
        let result: String = String.fromUtf8(uncompressed)
        @Assert(result, input)
    }

    @TestCase
    public func floatArray(): Unit {
        let data: Array<Float32> = [1.0, -0.3f32, 1.3, 234.4, 34.0]
        let compressed = Snappy.compress(data)
        let result = Snappy.uncompressFloatArray(compressed)
        @Assert(data, result)
    }

    @TestCase
    public func doubleArray(): Unit {
        let data: Array<Float64> = [1.0, -0.33, 1.3, 234.4, 34.0, 6.0]
        let compressed = Snappy.compress(data)
        let result = Snappy.uncompressDoubleArray(compressed)
        @Assert(data, result)
    }

    @TestCase
    public func longArray(): Unit {
        let data: Array<Int64> = [2, 3, 15, 4234, 43251531412342342, 23423422342]
        let compressed = Snappy.compress(data)
        let result = Snappy.uncompressLongArray(compressed)
        @Assert(data, result)
    }

    @TestCase
    public func shortArray(): Unit {
        let data: Array<Int16> = [432i16, -32267i16, 1i16, 3i16, 34i16, 43i16, 34i16, Int16.Max, -1i16]
        let compressed = Snappy.compress(data)
        let result = Snappy.uncompressShortArray(compressed)
        @Assert(data, result)
    }

    @TestCase
    public func intArray(): Unit {
        let data: Array<Int32> = [432, -32267, 1, 3, 34, 43, 34, Int32(Int16.Max), -1, Int32.Max, 3424, 43]
        let compressed = Snappy.compress(data)
        let result = Snappy.uncompressIntArray(compressed)
        @Assert(data, result)
    }

    @TestCase
    public func charArray(): Unit {
        let data = [r'你', r'e', r'l', r'l', r'o', r' ', r'W', r'o', r'r', r'l', r'd', r'!']
        let compressed = Snappy.compress(data)
        let result = Snappy.uncompressCharArray(compressed)
        @Assert(data, result)
    }

    @TestCase
    public func string(): Unit {
        let s = "Hello Snappy! Snappy! Snappy!"
        let compressed = Snappy.compress(s)
        let uncompressedString = Snappy.uncompressString(compressed)
        @Assert(s, uncompressedString)
    }

    @TestCase
    public func isValidCompressedData(): Unit {
        let b = [91u8, 34u8, 80u8, 73u8, 34u8, 93u8]
        @Assert(!Snappy.isValidCompressedBuffer(b))
        try {
            let uncompressed = Snappy.uncompress(b)
            @Assert(false)
        } catch (e: IOException) {
            @Assert(true)
        }
    }

    @TestCase
    public func isValidChunkLengthForSnappyInputStreamIn(): Unit {
        let data: Array<UInt8> = [0]
        let input = SnappyInputStream(ByteBuffer(data))
        let out = Array<UInt8>(50) {_ => 0}
        input.read(out)
    }

    @TestCase
    public func isInvalidChunkLengthForSnappyInputStreamInNegative(): Unit {
        let data: Array<UInt8> = [130, UInt8(UInt32(r'S')), UInt8(UInt32(r'N')), UInt8(UInt32(r'A')),
            UInt8(UInt32(r'P')), UInt8(UInt32(r'P')), UInt8(UInt32(r'Y')), 0, 0, 0, 0, 0, 0, 0, 0, 0, 127, 255, 255, 255]
        let input = SnappyInputStream(ByteBuffer(data))
        let out = Array<UInt8>(50) {_ => 0}
        @AssertThrows(input.read(out))
    }

    @TestCase
    public func isInvalidChunkLengthForSnappyInputStreamOutOfMemory(): Unit {
        let data: Array<UInt8> = [130, UInt8(UInt32(r'S')), UInt8(UInt32(r'N')), UInt8(UInt32(r'A')),
            UInt8(UInt32(r'P')), UInt8(UInt32(r'P')), UInt8(UInt32(r'Y')), 0, 0, 0, 0, 0, 0, 0, 0, 0, 127, 255, 255, 255]
        let input = SnappyInputStream(ByteBuffer(data))
        let out = Array<UInt8>(50) {_ => 0}
        try {
            input.read(out)
            @Assert(false)
        } catch (ignored: Exception) {
        }
    }

    @TestCase
    public func isInvalidChunkLengthForSnappyInputStream(): Unit {
        let data: Array<UInt8> = [130, UInt8(UInt32(r'S')), UInt8(UInt32(r'N')), UInt8(UInt32(r'A')),
            UInt8(UInt32(r'P')), UInt8(UInt32(r'P')), UInt8(UInt32(r'Y')), 0, 0, 0, 0, 0, 0, 0, 0, 0, 127, 255, 255, 255]
        let input = SnappyInputStream(ByteBuffer(data))
        let out = Array<UInt8>(50) {_ => 0}
        try {
            input.read(out)
            @Assert(false)
        } catch (error: SnappyError) {
            @Assert(error.errorCode, SnappyErrorCode.FAILED_TO_UNCOMPRESS)
        }
    }

    @TestCase
    public func isValidArrayInputLength(): Unit {
        let a = Snappy.compress(Array<Rune>(0) {_ => r'\u{0000}'})
        let b = Snappy.compress(Array<Float64>(0) {_ => 0.0})
        let c = Snappy.compress(Array<Float32>(0) {_ => 0.0})
        let d = Snappy.compress(Array<Int32>(0) {_ => 0})
        let e = Snappy.compress(Array<Int64>(0) {_ => 0})
        let f = Snappy.compress(Array<Int16>(0) {_ => 0})
        let g = Snappy.compress(Array<Rune>(10) {_ => r'\u{0000}'})
        let h = Snappy.compress(Array<Float64>(10) {_ => 0.0})
        let i = Snappy.compress(Array<Float32>(10) {_ => 0.0})
        let j = Snappy.compress(Array<Int32>(10) {_ => 0})
        let k = Snappy.compress(Array<Int64>(10) {_ => 0})
        let l = Snappy.compress(Array<Int16>(10) {_ => 0})
    }

    @Skip
    @TestCase
    public func isTooLargeDoubleArrayInputLength(): Unit {
        var arr = Array<Float64>(Int64(Int32.Max / 8 + 1)) {_ => 0.0}
        @AssertThrows(Snappy.compress(arr))
    }

    @Skip
    @TestCase
    public func isTooLargeCharArrayInputLength(): Unit {
        var arr = Array<Rune>(Int64(Int32.Max / 2 + 1)) {_ => r'\u{0000}'}
        @AssertThrows(Snappy.compress(arr))
    }

    @Skip
    @TestCase
    public func isTooLargeFloatArrayInputLength(): Unit {
        var arr = Array<Float32>(Int64(Int32.Max / 4 + 1)) {_ => 0.0}
        @AssertThrows(Snappy.compress(arr))
    }

    @Skip
    @TestCase
    public func isTooLargeIntArrayInputLength(): Unit {
        var arr = Array<Int32>(Int64(Int32.Max / 4 + 1)) {_ => 0}
        @AssertThrows(Snappy.compress(arr))
    }

    @Skip
    @TestCase
    public func isTooLargeLongArrayInputLength(): Unit {
        var arr = Array<Int64>(Int64(Int32.Max / 8 + 1)) {_ => 0}
        @AssertThrows(Snappy.compress(arr))
    }

    @Skip
    @TestCase
    public func isTooLargeShortArrayInputLength(): Unit {
        var arr = Array<Int16>(Int64(Int32.Max / 2 + 1)) {_ => 0}
        @AssertThrows(Snappy.compress(arr))
    }

    @TestCase
    public func isValidArrayInputLengthForBitShuffleShuffle(): Unit {
        let b = BitShuffle.shuffle(Array<Float64>(0) {_ => 0.0})
        let c = BitShuffle.shuffle(Array<Float32>(0) {_ => 0.0})
        let d = BitShuffle.shuffle(Array<Int32>(0) {_ => 0})
        let e = BitShuffle.shuffle(Array<Int64>(0) {_ => 0})
        let f = BitShuffle.shuffle(Array<Int16>(0) {_ => 0})
        let n = BitShuffle.shuffle(Array<Float64>(10) {_ => 0.0})
        let o = BitShuffle.shuffle(Array<Float32>(10) {_ => 0.0})
        let p = BitShuffle.shuffle(Array<Int32>(10) {_ => 0})
        let q = BitShuffle.shuffle(Array<Int64>(10) {_ => 0})
        let r = BitShuffle.shuffle(Array<Int16>(10) {_ => 0})
    }

    @Skip
    @TestCase
    public func isTooLargeDoubleArrayInputLengthForBitShuffleShuffle(): Unit {
        @AssertThrows(BitShuffle.shuffle(Array<Float64>(Int64(Int32.Max / 8 + 1)) { _ => 0.0 }))
    }

    @Skip
    @TestCase
    public func isTooLargeFloatArrayInputLengthForBitShuffleShuffle(): Unit {
        @AssertThrows(BitShuffle.shuffle(Array<Float32>(Int64(Int32.Max / 4 + 1)) { _ => 0.0 }))
    }

    @Skip
    @TestCase
    public func isTooLargeIntArrayInputLengthForBitShuffleShuffle(): Unit {
        @AssertThrows(BitShuffle.shuffle(Array<Float32>(Int64(Int32.Max / 4 + 1)) { _ => 0.0 }))
    }

    @Skip
    @TestCase
    public func isTooLargeLongArrayInputLengthForBitShuffleShuffle(): Unit {
        @AssertThrows(BitShuffle.shuffle(Array<Int64>(Int64(Int32.Max / 8 + 1)) { _ => 0 }))
    }

    @Skip
    @TestCase
    public func isTooLargeShortArrayInputLengthForBitShuffleShuffle(): Unit {
        @AssertThrows(BitShuffle.shuffle(Array<Int16>(Int64(Int32.Max / 2 + 1)) { _ => 0 }))
    }
}
