// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class BitShuffleTest {
    @TestCase
    public func inputBufferSizeCheck(): Unit {
        let inputBuf = Array<UInt8>(9) {_ => 0}
        let outputBuf = Array<UInt8>(8) {_ => 0}
        try {
            BitShuffle.shuffle(inputBuf, BitShuffleType.INT, outputBuf)
            @Assert(false)
        } catch (e: IllegalArgumentException) {
            @Assert(e.message.startsWith("input length must be a multiple of the given type size"))
        }
    }

    @TestCase
    public func inputBufferSizeCheck2(): Unit {
        let inputBuf = Array<UInt8>(9) {_ => 0}
        let outputBuf = Array<UInt8>(8) {_ => 0}
        try {
            BitShuffle.unshuffle(inputBuf, BitShuffleType.INT, outputBuf)
            @Assert(false)
        } catch (e: IllegalArgumentException) {
            @Assert(e.message.startsWith("length of input shuffled data must be a multiple of the given type size"))
        }
    }

    @TestCase
    public func outputBufferSizeCheck(): Unit {
        let inputBuf = Array<UInt8>(12) {_ => 0}
        let outputBuf = Array<UInt8>(3) {_ => 0}
        try {
            BitShuffle.shuffle(inputBuf, BitShuffleType.INT, outputBuf)
            @Assert(false)
        } catch (e: IllegalArgumentException) {
            @Assert(e.message == "not enough space for output")
        }
    }

    @TestCase
    public func outputBufferSizeCheck2(): Unit {
        let inputBuf = Array<UInt8>(12) {_ => 0}
        let outputBuf = Array<UInt8>(3) {_ => 0}
        try {
            BitShuffle.unshuffle(inputBuf, BitShuffleType.INT, outputBuf)
            @Assert(false)
        } catch (e: IllegalArgumentException) {
            @Assert(e.message == "not enough space for output")
        }
    }

    @TestCase
    public func shuffleDirectLongArray(): Unit {
        let testData = Array<UInt8>(3) {_ => 0}
        let shuffled = Array<UInt8>(3) {_ => 0}
        testData[0] = 2
        testData[1] = 3
        testData[2] = 15
        BitShuffle.shuffle(testData, BitShuffleType.BYTE, shuffled)
        let result = Array<UInt8>(48) {_ => 0}
        BitShuffle.unshuffle(shuffled, BitShuffleType.BYTE, result)
        println(result)
        @Assert(2, result[0])
        @Assert(3, result[1])
        @Assert(15, result[2])
    }

    @TestCase
    public func shuffleLongArray(): Unit {
        let data: Array<Int64> = [2, 3, 15, 4234, 43251531412342342, 23423422342]
        let shuffledData = BitShuffle.shuffle(data)
        let result = BitShuffle.unshuffleLongArray(shuffledData)
        @Assert(data, result)
    }

    @TestCase
    public func shuffleShortArray(): Unit {
        let data: Array<Int16> = [432i16, -32267i16, 1i16, 3i16, 34i16, 43i16, 34i16, Int16.Max, -1i16]
        let shuffledData = BitShuffle.shuffle(data)
        let result = BitShuffle.unshuffleShortArray(shuffledData)
        @Assert(data, result)
    }

    @TestCase
    public func shuffleIntArray(): Unit {
        let data: Array<Int32> = [432, -32267, 1, 3, 34, 43, 34, Int32(Int16.Max), -1, Int32.Max, 3424, 43]
        let shuffledData = BitShuffle.shuffle(data)
        let result = BitShuffle.unshuffleIntArray(shuffledData)
        @Assert(data, result)
    }

    @TestCase
    public func shuffleFloatArray(): Unit {
        let data: Array<Float32> = [100.0, 0.5, -0.1f32, 30.3, Float32.MinNormal, Float32(Float32.Max), Float32.Max, -0.1f32, Float32(Int32.Min)]
        let shuffledData = BitShuffle.shuffle(data)
        let result = BitShuffle.unshuffleFloatArray(shuffledData)
        @Assert(data, result)
    }

    @TestCase
    public func shuffleDoubleArray(): Unit {
        let data: Array<Float64> = [100.0, 0.5, Float64(-0.1f32), 30.3, Float64(Float32.MinNormal), Float64(Float32.Max), Float64(Float32.Max), Float64(-0.1f32), Float64(Int32.Min)]
        let shuffledData = BitShuffle.shuffle(data)
        let result = BitShuffle.unshuffleDoubleArray(shuffledData)
        @Assert(data, result)
    }
}
