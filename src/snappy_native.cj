/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

import std.io.IOException

foreign {
    func malloc(size: UIntNative): CPointer<Unit>

    func free(ptr: CPointer<Unit>): Unit

    func arrayCopyF64(ptr: CPointer<Float64>, offset: UIntNative, byteLength: UIntNative, dest: CPointer<UInt8>,
        dOffset: UIntNative): Unit

    func arrayCopyF64_2(ptr: CPointer<UInt8>, offset: UIntNative, byteLength: UIntNative, dest: CPointer<Float64>,
        dOffset: UIntNative): Unit

    func arrayCopyF32(ptr: CPointer<Float32>, offset: UIntNative, byteLength: UIntNative, dest: CPointer<UInt8>,
        dOffset: UIntNative): Unit

    func arrayCopyF32_2(ptr: CPointer<UInt8>, offset: UIntNative, byteLength: UIntNative, dest: CPointer<Float32>,
        dOffset: UIntNative): Unit

    func arrayCopyI64(ptr: CPointer<Int64>, offset: UIntNative, byteLength: UIntNative, dest: CPointer<UInt8>,
        dOffset: UIntNative): Unit

    func arrayCopyI64_2(ptr: CPointer<UInt8>, offset: UIntNative, byteLength: UIntNative, dest: CPointer<Int64>,
        dOffset: UIntNative): Unit

    func arrayCopyI32(ptr: CPointer<Int32>, offset: UIntNative, byteLength: UIntNative, dest: CPointer<UInt8>,
        dOffset: UIntNative): Unit

    func arrayCopyI32_2(ptr: CPointer<UInt8>, offset: UIntNative, byteLength: UIntNative, dest: CPointer<Int32>,
        dOffset: UIntNative): Unit

    func arrayCopyI16(ptr: CPointer<Int16>, offset: UIntNative, byteLength: UIntNative, dest: CPointer<UInt8>,
        dOffset: UIntNative): Unit

    func arrayCopyI16_2(ptr: CPointer<UInt8>, offset: UIntNative, byteLength: UIntNative, dest: CPointer<Int16>,
        dOffset: UIntNative): Unit

    func snappyRawUncompress(srcAddr: CPointer<UInt8>, length: UIntNative, destAddr: CPointer<UInt8>,
        err: CPointer<Bool>): UIntNative

    func snappyRawUncompressF32(srcAddr: CPointer<UInt8>, length: UIntNative, destAddr: CPointer<Float32>,
        err: CPointer<Bool>): UIntNative

    func snappyRawUncompressF64(srcAddr: CPointer<UInt8>, length: UIntNative, destAddr: CPointer<Float64>,
        err: CPointer<Bool>): UIntNative

    func snappyRawUncompressI64(srcAddr: CPointer<UInt8>, length: UIntNative, destAddr: CPointer<Int64>,
        err: CPointer<Bool>): UIntNative

    func snappyRawUncompressI32(srcAddr: CPointer<UInt8>, length: UIntNative, destAddr: CPointer<Int32>,
        err: CPointer<Bool>): UIntNative

    func snappyRawUncompressI16(srcAddr: CPointer<UInt8>, length: UIntNative, destAddr: CPointer<Int16>,
        err: CPointer<Bool>): UIntNative

    func snappyRawCompressU8(uncompressed: CPointer<UInt8>, upos: UIntNative, ulen: UIntNative,
        compressed: CPointer<UInt8>, cpos: UIntNative): UIntNative

    func snappyRawCompressF64(uncompressed: CPointer<Float64>, upos: UIntNative, ulen: UIntNative,
        compressed: CPointer<UInt8>, cpos: UIntNative): UIntNative

    func snappyRawCompressF32(uncompressed: CPointer<Float32>, upos: UIntNative, ulen: UIntNative,
        compressed: CPointer<UInt8>, cpos: UIntNative): UIntNative

    func snappyRawCompressI64(uncompressed: CPointer<Int64>, upos: UIntNative, ulen: UIntNative,
        compressed: CPointer<UInt8>, cpos: UIntNative): UIntNative

    func snappyRawCompressI32(uncompressed: CPointer<Int32>, upos: UIntNative, ulen: UIntNative,
        compressed: CPointer<UInt8>, cpos: UIntNative): UIntNative

    func snappyRawCompressI16(uncompressed: CPointer<Int16>, upos: UIntNative, ulen: UIntNative,
        compressed: CPointer<UInt8>, cpos: UIntNative): UIntNative

    func snappyRawCompress(srcAddr: CPointer<UInt8>, length: UIntNative, destAddr: CPointer<UInt8>): UIntNative

    func snappyMaxCompressedLength(size: UIntNative): UIntNative

    func snappyUncompressedLength(inputAddr: CPointer<UInt8>, length: UIntNative): UIntNative

    func snappyUncompressedLengthCpos(inputAddr: CPointer<UInt8>, cpos: UIntNative, length: UIntNative): UIntNative

    func snappyIsValidCompressedBuffer(inputAddr: CPointer<UInt8>, length: UIntNative): Bool

    func snappyIsValidCompressedBufferCpos(inputAddr: CPointer<UInt8>, cops: UIntNative, length: UIntNative): Bool
}

public class SnappyNative {
    static func rawCompress(input: Array<Byte>, inputOffset: UIntNative, inputByteLength: UIntNative,
        output: Array<Byte>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<UInt8>(p) }
        var i = 0
        while (i < input.size) {
            unsafe { pp.write(i, input[i]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(output.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<UInt8>(p2) }
        let length = Int64(unsafe {
            snappyRawCompressU8(pp, UIntNative(inputOffset), UIntNative(inputByteLength), pp2, 0)
        })
        i = 0
        while (i < length && i + Int64(outputOffset) < output.size) {
            unsafe { output[i + Int64(outputOffset)] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
        return length
    }

    static func rawCompress(input: Array<Float64>, inputOffset: UIntNative, inputByteLength: UIntNative,
        output: Array<Byte>, outputOffset: Int64): Int64 {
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
        let length = Int64(unsafe {
            snappyRawCompressF64(pp, UIntNative(inputOffset), UIntNative(inputByteLength), pp2, UIntNative(outputOffset)
            )
        })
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

    static func rawCompress(input: Array<Float32>, inputOffset: UIntNative, inputByteLength: UIntNative,
        output: Array<Byte>, outputOffset: Int64): Int64 {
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
        let length = Int64(unsafe {
            snappyRawCompressF32(pp, UIntNative(inputOffset), UIntNative(inputByteLength), pp2, UIntNative(outputOffset)
            )
        })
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

    static func rawCompress(input: Array<Int64>, inputOffset: UIntNative, inputByteLength: UIntNative,
        output: Array<Byte>, outputOffset: Int64): Int64 {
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
        let length = Int64(unsafe {
            snappyRawCompressI64(pp, UIntNative(inputOffset), UIntNative(inputByteLength), pp2, UIntNative(outputOffset)
            )
        })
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

    static func rawCompress(input: Array<Int32>, inputOffset: UIntNative, inputByteLength: UIntNative,
        output: Array<Byte>, outputOffset: Int64): Int64 {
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
        let length = Int64(unsafe {
            snappyRawCompressI32(pp, UIntNative(inputOffset), UIntNative(inputByteLength), pp2, UIntNative(outputOffset)
            )
        })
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

    static func rawCompress(input: Array<Int16>, inputOffset: UIntNative, inputByteLength: UIntNative,
        output: Array<Byte>, outputOffset: Int64): Int64 {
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
        let length = Int64(unsafe {
            snappyRawCompressI16(pp, UIntNative(inputOffset), UIntNative(inputByteLength), pp2, UIntNative(outputOffset)
            )
        })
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

    static func rawUncompress(input: Array<Byte>, inputOffset: UIntNative, inputLength: UIntNative,
        compressed: Array<Byte>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i + Int64(inputOffset) < input.size) {
            unsafe { pp.write(i, input[i + Int64(inputOffset)]) }
            i++
        }
        var max_size2: UIntNative = UIntNative(compressed.size)
        let raw_size = UIntNative(SnappyNative.uncompressedLength(input, 0, UIntNative(input.size)))
        if (max_size2 < raw_size) {
            max_size2 = raw_size
        }
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<UInt8>(p2) }
        var p3 = unsafe { malloc(4) }
        var ret = unsafe { CPointer<Bool>(p3) }
        unsafe { ret.write(true) }
        try {
            let length = Int64(unsafe { snappyRawUncompress(pp, inputLength, pp2, ret) })
            if (unsafe { ret.read() == false }) {
                throw IOException("FAILED_TO_UNCOMPRESS(5)")
            }
            i = 0
            while (i < length && i + Int64(outputOffset) < compressed.size) {
                unsafe { compressed[i + Int64(outputOffset)] = pp2.read(i) }
                i++
            }
            return length
        } catch (e: Exception) {
            throw e
        } finally {
            unsafe {
                free(p)
                free(p2)
                free(p3)
            }
        }
    }

    static func rawUncompress(input: Array<Byte>, inputOffset: UIntNative, inputLength: UIntNative,
        compressed: Array<Float32>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i + Int64(inputOffset) < input.size) {
            unsafe { pp.write(i, input[i + Int64(inputOffset)]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(compressed.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Float32>(p2) }
        var p3 = unsafe { malloc(4) }
        var ret = unsafe { CPointer<Bool>(p3) }
        unsafe { ret.write(true) }
        try {
            let length = Int64(unsafe { snappyRawUncompressF32(pp, inputLength, pp2, ret) })
            if (unsafe { ret.read() == false }) {
                throw IOException("FAILED_TO_UNCOMPRESS(5)")
            }
            i = 0
            while (i < compressed.size) {
                unsafe { compressed[i + Int64(outputOffset)] = pp2.read(i) }
                i++
            }
            return length
        } catch (e: Exception) {
            throw e
        } finally {
            unsafe {
                free(p)
                free(p2)
                free(p3)
            }
        }
    }

    static func rawUncompress(input: Array<Byte>, inputOffset: UIntNative, inputLength: UIntNative,
        compressed: Array<Float64>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i + Int64(inputOffset) < input.size) {
            unsafe { pp.write(i, input[i + Int64(inputOffset)]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(compressed.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Float64>(p2) }
        var p3 = unsafe { malloc(4) }
        var ret = unsafe { CPointer<Bool>(p3) }
        unsafe { ret.write(true) }
        try {
            let length = Int64(unsafe { snappyRawUncompressF64(pp, inputLength, pp2, ret) })
            if (unsafe { ret.read() == false }) {
                throw IOException("FAILED_TO_UNCOMPRESS(5)")
            }
            i = 0
            while (i < length / 8) {
                unsafe { compressed[i + Int64(outputOffset)] = pp2.read(i) }
                i++
            }
            return length
        } catch (e: Exception) {
            throw e
        } finally {
            unsafe {
                free(p)
                free(p2)
                free(p3)
            }
        }
    }

    static func rawUncompress(input: Array<Byte>, inputOffset: UIntNative, inputLength: UIntNative,
        compressed: Array<Int64>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i + Int64(inputOffset) < input.size) {
            unsafe { pp.write(i, input[i + Int64(inputOffset)]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(compressed.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Int64>(p2) }
        var p3 = unsafe { malloc(4) }
        var ret = unsafe { CPointer<Bool>(p3) }
        unsafe { ret.write(true) }
        try {
            let length = Int64(unsafe { snappyRawUncompressI64(pp, inputLength, pp2, ret) })
            if (unsafe { ret.read() == false }) {
                throw IOException("FAILED_TO_UNCOMPRESS(5)")
            }
            i = 0
            while (i < compressed.size) {
                unsafe { compressed[i + Int64(outputOffset)] = pp2.read(i) }
                i++
            }
            return length
        } catch (e: Exception) {
            throw e
        } finally {
            unsafe {
                free(p)
                free(p2)
                free(p3)
            }
        }
    }

    static func rawUncompress(input: Array<Byte>, inputOffset: UIntNative, inputLength: UIntNative,
        compressed: Array<Int32>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i + Int64(inputOffset) < input.size) {
            unsafe { pp.write(i, input[i + Int64(inputOffset)]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(compressed.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Int32>(p2) }
        var p3 = unsafe { malloc(4) }
        var ret = unsafe { CPointer<Bool>(p3) }
        unsafe { ret.write(true) }
        try {
            let length = Int64(unsafe { snappyRawUncompressI32(pp, inputLength, pp2, ret) })
            if (unsafe { ret.read() == false }) {
                throw IOException("FAILED_TO_UNCOMPRESS(5)")
            }
            i = 0
            while (i < compressed.size) {
                unsafe { compressed[i + Int64(outputOffset)] = pp2.read(i) }
                i++
            }
            return length
        } catch (e: Exception) {
            throw e
        } finally {
            unsafe {
                free(p)
                free(p2)
                free(p3)
            }
        }
    }

    static func rawUncompress(input: Array<Byte>, inputOffset: UIntNative, inputLength: UIntNative,
        compressed: Array<Int16>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i + Int64(inputOffset) < input.size) {
            unsafe { pp.write(i, input[i + Int64(inputOffset)]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(compressed.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Int16>(p2) }
        var p3 = unsafe { malloc(4) }
        var ret = unsafe { CPointer<Bool>(p3) }
        unsafe { ret.write(true) }
        try {
            let length = Int64(unsafe { snappyRawUncompressI16(pp, inputLength, pp2, ret) })

            if (unsafe { ret.read() == false }) {
                throw IOException("FAILED_TO_UNCOMPRESS(5)")
            }
            i = 0
            while (i < compressed.size) {
                unsafe { compressed[i + Int64(outputOffset)] = pp2.read(i) }
                i++
            }
            return length
        } catch (e: Exception) {
            throw e
        } finally {
            unsafe {
                free(p)
                free(p2)
                free(p3)
            }
        }
    }

    static func rawUncompress(input: Array<Byte>, inputOffset: UIntNative, inputLength: UIntNative,
        compressed: Array<Rune>, outputOffset: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i + Int64(inputOffset) < input.size) {
            unsafe { pp.write(i, input[i + Int64(inputOffset)]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(compressed.size)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<UInt8>(p2) }
        var p3 = unsafe { malloc(4) }
        var ret = unsafe { CPointer<Bool>(p3) }
        unsafe { ret.write(true) }
        try {
            let rawlength = unsafe { snappyRawUncompress(pp, inputLength, pp2, ret) }
            if (unsafe { ret.read() == false }) {
                throw IOException("FAILED_TO_UNCOMPRESS(5)")
            }
            i = 0
            var bytearray = Array<Byte>(Int64(rawlength), repeat: 0)
            while (i < Int64(rawlength)) {
                unsafe { bytearray[i + Int64(outputOffset)] = pp2.read(i) }
                i++
            }
            var runearray = String.fromUtf8(bytearray).toRuneArray()
            let length = runearray.size
            i = 0
            while (i < runearray.size) {
                unsafe { compressed[i + Int64(outputOffset)] = runearray[i] }
                i++
            }
            return length
        } catch (e: Exception) {
            throw e
        } finally {
            unsafe {
                free(p)
                free(p2)
                free(p3)
            }
        }
    }

    static func maxCompressedLength(source_bytes: UIntNative): Int64 {
        return unsafe { Int64(snappyMaxCompressedLength(UIntNative(source_bytes))) }
    }

    static func uncompressedLength(input: Array<Byte>, offset: UIntNative, len: UIntNative): Int64 {
        let max_size: UIntNative = UIntNative(input.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<UInt8>(p) }
        var i = 0
        while (i < input.size) {
            unsafe { pp.write(i, input[i]) }
            i++
        }
        Int64(unsafe { snappyUncompressedLengthCpos(pp, UIntNative(offset), UIntNative(len)) })
    }

    static func isValidCompressedBuffer(inputAddr: Array<Byte>, offset: UIntNative, len: UIntNative): Bool {
        let max_size: UIntNative = UIntNative(inputAddr.size * 4)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i < inputAddr.size) {
            unsafe { pp.write(i, inputAddr[i]) }
            i++
        }
        var res = unsafe {
            snappyIsValidCompressedBufferCpos(pp, offset, len)
        }
        unsafe { free(p) }
        return res
    }

    static func arrayCopyF64(src: Array<Float64>, offset: UIntNative, byteLength: UIntNative, dest: Array<Byte>,
        dOffset: UIntNative): Unit {
        let max_size: UIntNative = UIntNative(src.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Float64>(p) }
        var i = 0
        while (i + Int64(offset) < src.size) {
            unsafe { pp.write(i, src[i + Int64(offset)]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(dest.size)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Byte>(p2) }
        unsafe { arrayCopyF64(pp, 0, byteLength, pp2, 0) }
        i = 0
        while (i < dest.size) {
            unsafe { dest[i + Int64(dOffset)] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
    }

    static func arrayCopyF64_2(src: Array<Byte>, offset: UIntNative, byteLength: UIntNative, dest: Array<Float64>,
        dOffset: UIntNative): Unit {
        let max_size: UIntNative = UIntNative(src.size)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i + Int64(offset) < src.size) {
            unsafe { pp.write(i, src[i + Int64(offset)]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(dest.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Float64>(p2) }
        unsafe { arrayCopyF64_2(pp, 0, byteLength, pp2, 0) }
        i = 0
        var byteSize = byteLength / 8
        while (byteSize > 0) {
            unsafe { dest[i + Int64(dOffset)] = pp2.read(i) }
            i++
            byteSize--
        }
        unsafe {
            free(p)
            free(p2)
        }
    }

    static func arrayCopyF32(src: Array<Float32>, offset: UIntNative, byteLength: UIntNative, dest: Array<Byte>,
        dOffset: UIntNative): Unit {
        let max_size: UIntNative = UIntNative(src.size * 4)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Float32>(p) }
        var i = 0
        while (i + Int64(offset) < src.size) {
            unsafe { pp.write(i, src[i + Int64(offset)]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(dest.size)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Byte>(p2) }
        unsafe { arrayCopyF32(pp, 0, byteLength, pp2, 0) }
        i = 0
        while (i < dest.size) {
            unsafe { dest[i + Int64(dOffset)] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
    }

    static func arrayCopyF32_2(src: Array<Byte>, offset: UIntNative, byteLength: UIntNative, dest: Array<Float32>,
        dOffset: UIntNative): Unit {
        let max_size: UIntNative = UIntNative(src.size)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i + Int64(offset) < src.size) {
            unsafe { pp.write(i, src[i + Int64(offset)]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(dest.size * 4)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Float32>(p2) }
        unsafe { arrayCopyF32_2(pp, 0, byteLength, pp2, 0) }
        i = 0
        var byteSize = byteLength / 4
        while (byteSize > 0) {
            unsafe { dest[i + Int64(dOffset)] = pp2.read(i) }
            i++
            byteSize--
        }
        unsafe {
            free(p)
            free(p2)
        }
    }

    static func arrayCopyI64(src: Array<Int64>, offset: UIntNative, byteLength: UIntNative, dest: Array<Byte>,
        dOffset: UIntNative): Unit {
        let max_size: UIntNative = UIntNative(src.size * 8)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Int64>(p) }
        var i = 0
        while (i + Int64(offset) < src.size) {
            unsafe { pp.write(i, src[i + Int64(offset)]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(dest.size)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Byte>(p2) }
        unsafe { arrayCopyI64(pp, 0, byteLength, pp2, 0) }
        i = 0
        while (i < dest.size) {
            unsafe { dest[i + Int64(dOffset)] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
    }

    static func arrayCopyI64_2(src: Array<Byte>, offset: UIntNative, byteLength: UIntNative, dest: Array<Int64>,
        dOffset: UIntNative): Unit {
        let max_size: UIntNative = UIntNative(src.size)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i + Int64(offset) < src.size) {
            unsafe { pp.write(i, src[i + Int64(offset)]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(dest.size * 8)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Int64>(p2) }
        unsafe { arrayCopyI64_2(pp, 0, byteLength, pp2, 0) }
        i = 0
        var byteSize = byteLength / 8
        while (byteSize > 0) {
            unsafe { dest[i + Int64(dOffset)] = pp2.read(i) }
            i++
            byteSize--
        }
        unsafe {
            free(p)
            free(p2)
        }
    }

    static func arrayCopyI32(src: Array<Int32>, offset: UIntNative, byteLength: UIntNative, dest: Array<Byte>,
        dOffset: UIntNative): Unit {
        let max_size: UIntNative = UIntNative(src.size * 4)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Int32>(p) }
        var i = 0
        while (i + Int64(offset) < src.size) {
            unsafe { pp.write(i, src[i + Int64(offset)]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(dest.size)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Byte>(p2) }
        unsafe { arrayCopyI32(pp, 0, byteLength, pp2, 0) }
        i = 0
        while (i < dest.size) {
            unsafe { dest[i + Int64(dOffset)] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
    }

    static func arrayCopyI32_2(src: Array<Byte>, offset: UIntNative, byteLength: UIntNative, dest: Array<Int32>,
        dOffset: UIntNative): Unit {
        let max_size: UIntNative = UIntNative(src.size)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i + Int64(offset) < src.size) {
            unsafe { pp.write(i, src[i + Int64(offset)]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(dest.size * 4)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Int32>(p2) }
        unsafe { arrayCopyI32_2(pp, 0, byteLength, pp2, 0) }
        i = 0
        var byteSize = byteLength / 4
        while (byteSize > 0) {
            unsafe { dest[i + Int64(dOffset)] = pp2.read(i) }
            i++
            byteSize--
        }
        unsafe {
            free(p)
            free(p2)
        }
    }

    static func arrayCopyI16(src: Array<Int16>, offset: UIntNative, byteLength: UIntNative, dest: Array<Byte>,
        dOffset: UIntNative): Unit {
        let max_size: UIntNative = UIntNative(src.size * 2)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Int16>(p) }
        var i = 0
        while (i + Int64(offset) < src.size) {
            unsafe { pp.write(i, src[i + Int64(offset)]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(dest.size)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Byte>(p2) }
        unsafe { arrayCopyI16(pp, 0, byteLength, pp2, 0) }
        i = 0
        while (i < dest.size) {
            unsafe { dest[i + Int64(dOffset)] = pp2.read(i) }
            i++
        }
        unsafe {
            free(p)
            free(p2)
        }
    }

    static func arrayCopyI16_2(src: Array<Byte>, offset: UIntNative, byteLength: UIntNative, dest: Array<Int16>,
        dOffset: UIntNative): Unit {
        let max_size: UIntNative = UIntNative(src.size)
        var p = unsafe { malloc(max_size) }
        var pp = unsafe { CPointer<Byte>(p) }
        var i = 0
        while (i + Int64(offset) < src.size) {
            unsafe { pp.write(i, src[i + Int64(offset)]) }
            i++
        }
        let max_size2: UIntNative = UIntNative(dest.size * 2)
        var p2 = unsafe { malloc(max_size2) }
        var pp2 = unsafe { CPointer<Int16>(p2) }
        unsafe { arrayCopyI16_2(pp, 0, byteLength, pp2, 0) }
        i = 0
        var byteSize = byteLength / 2
        while (byteSize > 0) {
            unsafe { dest[i + Int64(dOffset)] = pp2.read(i) }
            i++
            byteSize--
        }
        unsafe {
            free(p)
            free(p2)
        }
    }
}
