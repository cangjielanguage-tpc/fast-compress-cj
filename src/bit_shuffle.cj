/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

import std.io.IOException

public open class BitShuffle {

    /**
     * Apply a bit-shuffling filter into the content in the given input buffer. After bit-shuffling,
     * you can retrieve the shuffled data from the output buffer [pos() ...limit())
     * (shuffled data size = limit() - pos() = remaining()).
     *
     * @param input buffer[pos() ... limit()) containing the input data
     * @param type element type of the input data
     * @param shuffled output of the shuffled data. Uses range [pos()..].
     * @return byte size of the shuffled data.
     * @throws SnappyError when the input is not a direct buffer
     * @throws IllegalArgumentException when the input length is not a multiple of the given type size
     */
    public static func shuffle(input: Array<Byte>, Type: BitShuffleType, shuffled: Array<Byte>): Int64 {
        let uPos: UIntNative = 0
        let uLen: UIntNative = UIntNative(input.size)
        let typeSize = UIntNative(Type.getTypeSize())
        if (uLen % typeSize != 0) {
            throw IllegalArgumentException("input length must be a multiple of the given type size: ${typeSize}")
        }
        if (shuffled.size < input.size) {
            throw IllegalArgumentException("not enough space for output")
        }
        let numProcessed = BitShuffleNative.shuffle(input, uPos, typeSize, uLen, shuffled, 0)
        if (!(numProcessed == Int64(uLen))) {
            throw IOException("shuffle failed")
        }
        //shuffled.limit(shuffled.position() + numProcessed)
        return numProcessed
    }

    /**
     * Apply a bit-shuffling filter into the input short array.
     *
     * @param input
     * @return bit-shuffled byte array
     * @throws IOException
     */
    public static func shuffle(input: Array<Int16>): Array<UInt8> {
        if (Int32(input.size) * 2 < Int32(input.size)) {
            throw SnappyError(SnappyErrorCode.TOO_LARGE_INPUT, "input array size is too large: ${input.size}")
        }
        let output = Array<UInt8>(Int64(Int32(input.size) * 2)) { _ => 0 }
        let numProcessed = BitShuffleNative.shuffle(input, 0, 2, UIntNative(input.size) * 2, output, 0)
        if (!(numProcessed == (input.size) * 2)) {
            throw IOException("shuffle failed")
        }
        return output
    }

    /**
     * Apply a bit-shuffling filter into the input int array.
     *
     * @param input
     * @return bit-shuffled byte array
     * @throws IOException
     */
    public static func shuffle(input: Array<Int32>): Array<UInt8> {
        if (Int32(input.size) * 4 < Int32(input.size)) {
            throw SnappyError(SnappyErrorCode.TOO_LARGE_INPUT, "input array size is too large: ${input.size}")
        }
        let output = Array<UInt8>(Int64(Int32(input.size) * 4)) { _ => 0 }
        let numProcessed = BitShuffleNative.shuffle(input, 0, 4, UIntNative(input.size) * 4, output, 0)
        if (!(numProcessed == (input.size) * 4)) {
            throw IOException("shuffle failed")
        }
        return output
    }

    /**
     * Apply a bit-shuffling filter into the input long array.
     *
     * @param input
     * @return bit-shuffled byte array
     * @throws IOException
     */
    public static func shuffle(input: Array<Int64>): Array<UInt8> {
        if (Int32(input.size) * 8 < Int32(input.size)) {
            throw SnappyError(SnappyErrorCode.TOO_LARGE_INPUT, "input array size is too large: ${input.size}")
        }
        let output = Array<UInt8>(Int64(Int32(input.size) * 8)) { _ => 0 }
        let numProcessed = BitShuffleNative.shuffle(input, 0, 8, UIntNative(input.size) * 8, output, 0)
        if (!(numProcessed == (input.size) * 8)) {
            throw IOException("shuffle failed")
        }
        return output
    }

    /**
     * Apply a bit-shuffling filter into the input float array.
     *
     * @param input
     * @return bit-shuffled byte array
     * @throws IOException
     */
    public static func shuffle(input: Array<Float32>): Array<UInt8> {
        if (Int32(input.size) * 4 < Int32(input.size)) {
            throw SnappyError(SnappyErrorCode.TOO_LARGE_INPUT, "input array size is too large: ${input.size}")
        }
        let output = Array<UInt8>(Int64(Int32(input.size) * 4)) { _ => 0 }
        let numProcessed = BitShuffleNative.shuffle(input, 0, 4, UIntNative(input.size) * 4, output, 0)
        if (!(numProcessed == (input.size) * 4)) {
            throw IOException("shuffle failed")
        }
        return output
    }

    /**
     * Apply a bit-shuffling filter into the input double array.
     *
     * @param input
     * @return bit-shuffled byte array
     * @throws IOException
     */
    public static func shuffle(input: Array<Float64>): Array<UInt8> {
        if (Int32(input.size) * 8 < Int32(input.size)) {
            throw SnappyError(SnappyErrorCode.TOO_LARGE_INPUT, "input array size is too large: ${input.size}")
        }
        let output = Array<UInt8>(Int64(Int32(input.size) * 8)) { _ => 0 }
        let numProcessed = BitShuffleNative.shuffle(input, 0, 8, UIntNative(input.size) * 8, output, 0)
        if (!(numProcessed == (input.size) * 8)) {
            throw IOException("unshuffle failed")
        }
        return output
    }

    /**
     * Convert the input bit-shuffled byte array into an original array. The result is dumped
     * to the specified output buffer.
     *
     * @param shuffled buffer[pos() ... limit()) containing the input shuffled data
     * @param type element type of the input data
     * @param output output of the the original data. It uses buffer[pos()..]
     * @return byte size of the unshuffled data.
     * @throws IOException when failed to unshuffle the given input
     * @throws SnappyError when the input is not a direct buffer
     * @throws IllegalArgumentException when the length of input shuffled data is not a multiple of the given type size
     */
    public static func unshuffle(shuffled: Array<Byte>, Type: BitShuffleType, output: Array<Byte>): Int64 {
        let uPos: UIntNative = 0
        let uLen: UIntNative = UIntNative(shuffled.size)
        let typeSize = UIntNative(Type.getTypeSize())
        if (uLen % typeSize != 0) {
            throw IllegalArgumentException("length of input shuffled data must be a multiple of the given type size: ${typeSize}")
        }
        if (output.size < shuffled.size) {
            throw IllegalArgumentException("not enough space for output")
        }
        let numProcessed = BitShuffleNative.unshuffle(shuffled, uPos, typeSize, uLen, output, 0)
        if (!(numProcessed == Int64(uLen))) {
            throw IOException("unshuffle failed")
        }
        //shuffled.limit(shuffled.position() + numProcessed)
        return numProcessed
    }

    /**
     * Convert the input bit-shuffled byte array into an original short array.
     *
     * @param input
     * @return a short array
     * @throws IOException
     */
    public static func unshuffleShortArray(input: Array<UInt8>): Array<Int16> {
        let output = Array<Int16>(Int64(Int32(input.size) / 2)) { _ => 0 }
        let numProcessed = BitShuffleNative.unshuffle(input, 0, 2, UIntNative(input.size), output, 0)
        if (!(numProcessed == (input.size))) {
            throw IOException("unshuffle failed")
        }
        return output
    }

    /**
     * Convert the input bit-shuffled byte array into an original int array.
     *
     * @param input
     * @return an int array
     * @throws IOException
     */
    public static func unshuffleIntArray(input: Array<UInt8>): Array<Int32> {
        let output = Array<Int32>(Int64(Int32(input.size) / 4)) { _ => 0 }
        let numProcessed = BitShuffleNative.unshuffle(input, 0, 4, UIntNative(input.size), output, 0)
        if (!(numProcessed == (input.size))) {
            throw IOException("unshuffle failed")
        }
        return output
    }

    /**
     * Convert the input bit-shuffled byte array into an original long array.
     *
     * @param input
     * @return a long array
     * @throws IOException
     */
    public static func unshuffleLongArray(input: Array<UInt8>): Array<Int64> {
        let output = Array<Int64>(Int64(Int32(input.size) / 8)) { _ => 0 }
        let numProcessed = BitShuffleNative.unshuffle(input, 0, 8, UIntNative(input.size), output, 0)
        if (!(numProcessed == (input.size))) {
            throw IOException("unshuffle failed")
        }
        return output
    }

    /**
     * Convert the input bit-shuffled byte array into an original float array.
     *
     * @param input
     * @return an float array
     * @throws IOException
     */
    public static func unshuffleFloatArray(input: Array<UInt8>): Array<Float32> {
        let output = Array<Float32>(Int64(Int32(input.size) / 4)) { _ => 0.0 }
        let numProcessed = BitShuffleNative.unshuffle(input, 0, 4, UIntNative(input.size), output, 0)
        if (!(numProcessed == (input.size))) {
            throw IOException("unshuffle failed")
        }
        return output
    }

    /**
     * Convert the input bit-shuffled byte array into an original double array.
     *
     * @param input
     * @return a double array
     * @throws IOException
     */
    public static func unshuffleDoubleArray(input: Array<UInt8>): Array<Float64> {
        let output = Array<Float64>(Int64(Int32(input.size) / 8)) { _ => 0.0 }
        let numProcessed = BitShuffleNative.unshuffle(input, 0, 8, UIntNative(input.size), output, 0)
        if (!(numProcessed == (input.size))) {
            throw IOException("unshuffle failed")
        }
        return output
    }
}