/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights reserved.
 */

package snappy4cj

foreign {
    func bitshuffleBitShuffle(input: CPointer<UInt8>, inputOffset: UIntNative, typeSize: UIntNative, length: UIntNative,
        output: CPointer<UInt8>, outputOffset: UIntNative): Int64

    func bitshuffleBitShuffleI64(input: CPointer<Int64>, inputOffset: UIntNative, typeSize: UIntNative,
        length: UIntNative, output: CPointer<UInt8>, outputOffset: UIntNative): Int64

    func bitshuffleBitShuffleI32(input: CPointer<Int32>, inputOffset: UIntNative, typeSize: UIntNative,
        length: UIntNative, output: CPointer<UInt8>, outputOffset: UIntNative): Int64

    func bitshuffleBitShuffleI16(input: CPointer<Int16>, inputOffset: UIntNative, typeSize: UIntNative,
        length: UIntNative, output: CPointer<UInt8>, outputOffset: UIntNative): Int64

    func bitshuffleBitShuffleF64(input: CPointer<Float64>, inputOffset: UIntNative, typeSize: UIntNative,
        length: UIntNative, output: CPointer<UInt8>, outputOffset: UIntNative): Int64

    func bitshuffleBitShuffleF32(input: CPointer<Float32>, inputOffset: UIntNative, typeSize: UIntNative,
        length: UIntNative, output: CPointer<UInt8>, outputOffset: UIntNative): Int64

    func bitshuffleBitUnShuffle(input: CPointer<UInt8>, inputOffset: UIntNative, typeSize: UIntNative,
        length: UIntNative, output: CPointer<UInt8>, outputOffset: UIntNative): Int64

    func bitshuffleBitUnShuffleI64(input: CPointer<UInt8>, inputOffset: UIntNative, typeSize: UIntNative,
        length: UIntNative, output: CPointer<Int64>, outputOffset: UIntNative): Int64

    func bitshuffleBitUnShuffleI32(input: CPointer<UInt8>, inputOffset: UIntNative, typeSize: UIntNative,
        length: UIntNative, output: CPointer<Int32>, outputOffset: UIntNative): Int64

    func bitshuffleBitUnShuffleI16(input: CPointer<UInt8>, inputOffset: UIntNative, typeSize: UIntNative,
        length: UIntNative, output: CPointer<Int16>, outputOffset: UIntNative): Int64

    func bitshuffleBitUnShuffleF64(input: CPointer<UInt8>, inputOffset: UIntNative, typeSize: UIntNative,
        length: UIntNative, output: CPointer<Float64>, outputOffset: UIntNative): Int64

    func bitshuffleBitUnShuffleF32(input: CPointer<UInt8>, inputOffset: UIntNative, typeSize: UIntNative,
        length: UIntNative, output: CPointer<Float32>, outputOffset: UIntNative): Int64
}

public class BitShuffleNative {
    static func shuffle(input: Array<Byte>, inputOffset: UIntNative, typeSize: UIntNative, byteLength: UIntNative,
        output: Array<Byte>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i < input.size) {
            unsafe { pp.write(i, input[i]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(output.size)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<UInt8>(p2) }
        var length = unsafe { bitshuffleBitShuffle(pp, inputOffset, typeSize, byteLength, pp2, outputOffset) }
        i = 0
        println("length=${length}")
        while (i < length) {
            unsafe { output[i] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
        return length
    }

    static func shuffle(input: Array<Int64>, inputOffset: UIntNative, typeSize: UIntNative, byteLength: UIntNative,
        output: Array<Byte>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Int64>(p) }
        var i = 0
        while (i < input.size) {
            unsafe { pp.write(i, input[i]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(output.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<UInt8>(p2) }
        var length = unsafe { bitshuffleBitShuffleI64(pp, inputOffset, typeSize, byteLength, pp2, outputOffset) }
        i = 0
        while (i < length) {
            unsafe { output[i] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
        return length
    }

    static func shuffle(input: Array<Int32>, inputOffset: UIntNative, typeSize: UIntNative, byteLength: UIntNative,
        output: Array<Byte>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Int32>(p) }
        var i = 0
        while (i < input.size) {
            unsafe { pp.write(i, input[i]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(output.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<UInt8>(p2) }
        var length = unsafe { bitshuffleBitShuffleI32(pp, inputOffset, typeSize, byteLength, pp2, outputOffset) }
        i = 0
        while (i < length) {
            unsafe { output[i] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
        return length
    }

    static func shuffle(input: Array<Int16>, inputOffset: UIntNative, typeSize: UIntNative, byteLength: UIntNative,
        output: Array<Byte>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Int16>(p) }
        var i = 0
        while (i < input.size) {
            unsafe { pp.write(i, input[i]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(output.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<UInt8>(p2) }
        var length = unsafe { bitshuffleBitShuffleI16(pp, inputOffset, typeSize, byteLength, pp2, outputOffset) }
        i = 0
        while (i < length) {
            unsafe { output[i] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
        return length
    }

    static func shuffle(input: Array<Float64>, inputOffset: UIntNative, typeSize: UIntNative, byteLength: UIntNative,
        output: Array<Byte>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Float64>(p) }
        var i = 0
        while (i < input.size) {
            unsafe { pp.write(i, input[i]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(output.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<UInt8>(p2) }
        var length = unsafe { bitshuffleBitShuffleF64(pp, inputOffset, typeSize, byteLength, pp2, outputOffset) }
        i = 0
        while (i < length) {
            unsafe { output[i] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
        return length
    }

    static func shuffle(input: Array<Float32>, inputOffset: UIntNative, typeSize: UIntNative, byteLength: UIntNative,
        output: Array<Byte>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Float32>(p) }
        var i = 0
        while (i < input.size) {
            unsafe { pp.write(i, input[i]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(output.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<UInt8>(p2) }
        var length = unsafe { bitshuffleBitShuffleF32(pp, inputOffset, typeSize, byteLength, pp2, outputOffset) }
        i = 0
        while (i < length) {
            unsafe { output[i] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
        return length
    }

    static func unshuffle(input: Array<Byte>, inputOffset: UIntNative, typeSize: UIntNative, byteLength: UIntNative,
        output: Array<Byte>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i < input.size) {
            unsafe { pp.write(i, input[i]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(output.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<UInt8>(p2) }
        println(inputOffset)
        println(typeSize)
        println(byteLength)
        println(outputOffset)
        let length = unsafe { bitshuffleBitUnShuffle(pp, inputOffset, typeSize, byteLength, pp2, outputOffset) }
        i = 0
        while (i < output.size) {
            unsafe { output[i] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
        return length
    }

    static func unshuffle(input: Array<Byte>, inputOffset: UIntNative, typeSize: UIntNative, byteLength: UIntNative,
        output: Array<Float64>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i < input.size) {
            unsafe { pp.write(i, input[i]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(output.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Float64>(p2) }
        let length = unsafe { bitshuffleBitUnShuffleF64(pp, inputOffset, typeSize, byteLength, pp2, outputOffset) }
        i = 0
        while (i < output.size) {
            unsafe { output[i] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
        return length
    }

    static func unshuffle(input: Array<Byte>, inputOffset: UIntNative, typeSize: UIntNative, byteLength: UIntNative,
        output: Array<Float32>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i < input.size) {
            unsafe { pp.write(i, input[i]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(output.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Float32>(p2) }
        let length = unsafe { bitshuffleBitUnShuffleF32(pp, inputOffset, typeSize, byteLength, pp2, outputOffset) }
        i = 0
        while (i < output.size) {
            unsafe { output[i] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
        return length
    }

    static func unshuffle(input: Array<Byte>, inputOffset: UIntNative, typeSize: UIntNative, byteLength: UIntNative,
        output: Array<Int64>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i < input.size) {
            unsafe { pp.write(i, input[i]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(output.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Int64>(p2) }
        let length = unsafe { bitshuffleBitUnShuffleI64(pp, inputOffset, typeSize, byteLength, pp2, outputOffset) }
        i = 0
        while (i < output.size) {
            unsafe { output[i] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
        return length
    }

    static func unshuffle(input: Array<Byte>, inputOffset: UIntNative, typeSize: UIntNative, byteLength: UIntNative,
        output: Array<Int32>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i < input.size) {
            unsafe { pp.write(i, input[i]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(output.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Int32>(p2) }
        let length = unsafe { bitshuffleBitUnShuffleI32(pp, inputOffset, typeSize, byteLength, pp2, outputOffset) }
        i = 0
        while (i < output.size) {
            unsafe { output[i] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
        return length
    }

    static func unshuffle(input: Array<Byte>, inputOffset: UIntNative, typeSize: UIntNative, byteLength: UIntNative,
        output: Array<Int16>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i < input.size) {
            unsafe { pp.write(i, input[i]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(output.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Int16>(p2) }
        let length = unsafe { bitshuffleBitUnShuffleI16(pp, inputOffset, typeSize, byteLength, pp2, outputOffset) }
        i = 0
        while (i < output.size) {
            unsafe { output[i] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
        return length
    }
}
