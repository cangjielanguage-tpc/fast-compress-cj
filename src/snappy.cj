/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

import charset4cj.charset.*
import charset4cj.charset.encoding.*

public open class Snappy {

    /**
     * Get the native library version of the snappy
     *
     * @return native library version
     */
    public static func getNativeLibraryVersion(): String {
        return "1.1.10"
    }

    /**
     * Copy bytes from source to destination
     *
     * @param src pointer to the source array
     * @param offset byte offset in the source array
     * @param byteLength the number of bytes to copy
     * @param dest pointer to the destination array
     * @param dest_offset byte offset in the destination array
     * @throws IOException
     */
    public static func arrayCopy(src: Array<UInt8>, offset: Int64, byteLength: Int64, dest: Array<UInt8>,
        dest_offset: Int64): Unit {
        src.copyTo(dest, offset, dest_offset, byteLength)
    }

    /**
     * High-level API for compressing the input byte array. This method performs
     * array copy to generate the result. If you want to reduce the memory copy
     * cost, use {@link #compress(byte[], int, int, byte[], int)} or
     * {@link #compress(ByteBuffer, ByteBuffer)}.
     *
     * @param input the input data
     * @return the compressed byte array
     * @throws IOException
     */
    public static func compress(input: Array<UInt8>): Array<UInt8> {
        return rawCompress(input, UIntNative(input.size))
    }

    /**
     * Compress the content in the given input buffer. After the compression,
     * you can retrieve the compressed data from the output buffer [pos() ...
     * limit()) (compressed data size = limit() - pos() = remaining())
     *
     * @param uncompressed buffer[pos() ... limit()) containing the input data
     * @param compressed output of the compressed data. Uses range [pos()..].
     * @return byte size of the compressed data.
     * @throws SnappyError when the input is not a direct buffer
     */
    public static func compress(uncompressed: Array<UInt8>, compressed: Array<UInt8>): Int64 {
        let uPos: UIntNative = 0
        let uLen: UIntNative = UIntNative(uncompressed.size)
        let cPos: UIntNative = 0
        let compressedSize = SnappyNative.rawCompress(uncompressed, uPos, uLen, compressed, cPos)
        return compressedSize
    }

    /**
     * Compress the input buffer content in [inputOffset,
     * ...inputOffset+inputLength) then output to the specified output buffer.
     *
     * @param input
     * @param inputOffset
     * @param inputLength
     * @param output
     * @param outputOffset
     * @return byte size of the compressed data
     * @throws IOException when failed to access the input/output buffer
     */
    public static func compress(input: Array<UInt8>, inputOffset: UIntNative, inputLength: UIntNative,
        output: Array<UInt8>, outputOffset: UIntNative): Int64 {
        return rawCompress(input, inputOffset, inputLength, output, outputOffset)
    }

    /**
     * Compress the input char array
     *
     * @param input
     * @return the compressed data
     */
    public static func compress(input: Array<Rune>): Array<UInt8> {
        try {
            let byteSize: Int32 = Int32(input.size)
            return rawCompress(input, UIntNative(byteSize))
        } catch (e: OverflowException) {
            throw SnappyError(SnappyErrorCode.TOO_LARGE_INPUT, "input array size is too large: ${input.size}")
        }
    }

    /**
     * Compress the input double array
     *
     * @param input
     * @return the compressed data
     */
    public static func compress(input: Array<Float64>): Array<UInt8> {
        try {
            let byteSize: Int32 = Int32(input.size) * 8
            return rawCompress(input, UIntNative(byteSize))
        } catch (e: OverflowException) {
            throw SnappyError(SnappyErrorCode.TOO_LARGE_INPUT, "input array size is too large: ${input.size}")
        }
    }

    /**
     * Compress the input float array
     *
     * @param input
     * @return the compressed data
     */
    public static func compress(input: Array<Float32>): Array<UInt8> {
        try {
            let byteSize: Int32 = Int32(input.size) * 4
            return rawCompress(input, UIntNative(byteSize))
        } catch (e: OverflowException) {
            throw SnappyError(SnappyErrorCode.TOO_LARGE_INPUT, "input array size is too large: ${input.size}")
        }
    }

    /**
     * Compress the input int array
     *
     * @param input
     * @return the compressed data
     */
    public static func compress(input: Array<Int32>): Array<UInt8> {
        try {
            let byteSize: Int32 = Int32(input.size) * 4
            return rawCompress(input, UIntNative(byteSize))
        } catch (e: OverflowException) {
            throw SnappyError(SnappyErrorCode.TOO_LARGE_INPUT, "input array size is too large: ${input.size}")
        }
    }

    /**
     * Compress the input long array
     *
     * @param input
     * @return the compressed data
     */
    public static func compress(input: Array<Int64>): Array<UInt8> {
        try {
            let byteSize: Int32 = Int32(input.size) * 8
            return rawCompress(input, UIntNative(byteSize))
        } catch (e: OverflowException) {
            throw SnappyError(SnappyErrorCode.TOO_LARGE_INPUT, "input array size is too large: ${input.size}")
        }
    }

    /**
     * Compress the input short array
     *
     * @param input
     * @return the compressed data
     */
    public static func compress(input: Array<Int16>): Array<UInt8> {
        try {
            let byteSize: Int32 = Int32(input.size) * 2
            return rawCompress(input, UIntNative(byteSize))
        } catch (e: OverflowException) {
            throw SnappyError(SnappyErrorCode.TOO_LARGE_INPUT, "input array size is too large: ${input.size}")
        }
    }

    /**
     * Compress the input String
     *
     * @param s
     * @return the compressed data
     * @throws IOException
     */
    public static func compress(s: String): Array<UInt8> {
        return compress(s, "UTF-8")
    }

    /**
     * Compress the input string using the given encoding
     *
     * @param s
     * @param encoding
     * @return the compressed data
     * @throws UnsupportedEncodingException
     * @throws IOException
     */
    public static func compress(s: String, encoding: String): Array<UInt8> {
        var charset: ?Charset = Charsets.forName(encoding);
        if (let Some(v) <- charset) {
            let decoder = v.newEncoder()
            let data = decoder.encode(s)
            return compress(data)
        }
        throw SnappyError(SnappyErrorCode.PARSING_ERROR, "Unsupported Encoding")
    }

    /**
     * Compress the input string using the given encoding
     *
     * @param s
     * @param encoding
     * @return the compressed data
     * @throws UnsupportedEncodingException
     * @throws IOException
     */
    public static func compress(s: String, encoding: Charset): Array<UInt8> {
        let encoder = encoding.newEncoder()
        let src: Array<UInt8> = encoder.encode(s)
        return compress(src)
    }

    /**
     * Returns true iff the contents of compressed buffer [offset,
     * offset+length) can be uncompressed successfully. Does not return the
     * uncompressed data. Takes time proportional to the input length, but is
     * usually at least a factor of four faster than actual decompression.
     */
    public static func isValidCompressedBuffer(input: Array<UInt8>): Bool {
        return isValidCompressedBuffer(input, 0, UIntNative(input.size))
    }

    /**
     * Returns true iff the contents of compressed buffer [offset,
     * offset+length) can be uncompressed successfully. Does not return the
     * uncompressed data. Takes time proportional to the input length, but is
     * usually at least a factor of four faster than actual decompression.
     */
    public static func isValidCompressedBuffer(inputAddr: Array<UInt8>, offset: UIntNative, length: UIntNative): Bool {
        return SnappyNative.isValidCompressedBuffer(inputAddr, offset, length)
    }

    /**
     * Get the maximum byte size needed for compressing data of the given byte
     * size.
     *
     * @param byteSize byte size of the data to compress
     * @return maximum byte size of the compressed data
     */
    public static func maxCompressedLength(byteSize: UIntNative): Int64 {
        return SnappyNative.maxCompressedLength(byteSize)
    }

    /**
     * Compress the input data and produce a byte array of the uncompressed data
     *
     * @param data input array. The input MUST be an array type
     * @param byteSize the input byte size
     * @return compressed data
     */
    public static func rawCompress(data: Array<Byte>, byteSize: UIntNative): Array<UInt8> {
        let buf = Array<UInt8>(Int64(Snappy.maxCompressedLength(byteSize))) {_ => 0}
        let compressedByteSize = SnappyNative.rawCompress(data, 0, byteSize, buf, 0)
        let result = Array<UInt8>(Int64(compressedByteSize)) {_ => 0}
        buf.copyTo(result, 0, 0, compressedByteSize)
        return result
    }

    public static func rawCompress(data: Array<Rune>, byteSize: UIntNative): Array<UInt8> {
        var arr = String(data[0..Int64(byteSize)]).toArray()
        let buf = Array<UInt8>(Int64(Snappy.maxCompressedLength(UIntNative(arr.size)))) {_ => 0}
        let compressedByteSize = SnappyNative.rawCompress(arr, 0, UIntNative(arr.size), buf, 0)
        let result = Array<UInt8>(Int64(compressedByteSize)) {_ => 0}
        buf.copyTo(result, 0, 0, compressedByteSize)
        return result
    }

    public static func rawCompress(data: Array<Float64>, byteSize: UIntNative): Array<UInt8> {
        let buf = Array<UInt8>(Int64(Snappy.maxCompressedLength(byteSize))) {_ => 0}
        let compressedByteSize = SnappyNative.rawCompress(data, 0, byteSize, buf, 0)
        let result = Array<UInt8>(Int64(compressedByteSize)) {_ => 0}
        buf.copyTo(result, 0, 0, compressedByteSize)
        return result
    }

    public static func rawCompress(data: Array<Float32>, byteSize: UIntNative): Array<UInt8> {
        let buf = Array<UInt8>(Int64(Snappy.maxCompressedLength(byteSize))) {_ => 0}
        let compressedByteSize = SnappyNative.rawCompress(data, 0, byteSize, buf, 0)
        let result = Array<UInt8>(Int64(compressedByteSize)) {_ => 0}
        buf.copyTo(result, 0, 0, compressedByteSize)
        return result
    }

    public static func rawCompress(data: Array<Int64>, byteSize: UIntNative): Array<UInt8> {
        let buf = Array<UInt8>(Int64(Snappy.maxCompressedLength(byteSize))) {_ => 0}
        let compressedByteSize = SnappyNative.rawCompress(data, 0, byteSize, buf, 0)
        let result = Array<UInt8>(Int64(compressedByteSize)) {_ => 0}
        buf.copyTo(result, 0, 0, compressedByteSize)
        return result
    }

    public static func rawCompress(data: Array<Int32>, byteSize: UIntNative): Array<UInt8> {
        let buf = Array<UInt8>(Int64(Snappy.maxCompressedLength(byteSize))) {_ => 0}
        let compressedByteSize = SnappyNative.rawCompress(data, 0, byteSize, buf, 0)
        let result = Array<UInt8>(Int64(compressedByteSize)) {_ => 0}
        buf.copyTo(result, 0, 0, compressedByteSize)
        return result
    }

    public static func rawCompress(data: Array<Int16>, byteSize: UIntNative): Array<UInt8> {
        let buf = Array<UInt8>(Int64(Snappy.maxCompressedLength(byteSize))) {_ => 0}
        let compressedByteSize = SnappyNative.rawCompress(data, 0, byteSize, buf, 0)
        let result = Array<UInt8>(Int64(compressedByteSize)) {_ => 0}
        buf.copyTo(result, 0, 0, compressedByteSize)
        return result
    }

    /**
     * Compress the input buffer [offset,... ,offset+length) contents, then
     * write the compressed data to the output buffer[offset, ...)
     *
     * @param input input array. This MUST be a primitive array type
     * @param inputOffset byte offset at the output array
     * @param inputLength byte length of the input data
     * @param output output array. This MUST be a primitive array type
     * @param outputOffset byte offset at the output array
     * @return byte size of the compressed data
     * @throws IOException
     */
    public static func rawCompress(input: Array<Byte>, inputOffset: UIntNative, inputLength: UIntNative,
        output: Array<UInt8>, outputOffset: UIntNative): Int64 {
        let compressedSize = SnappyNative.rawCompress(input, inputOffset, inputLength, output, outputOffset)
        return compressedSize
    }

    /**
     * Uncompress the content in the input buffer. The uncompressed data is
     * written to the output buffer.
     * <p/>
     * Note that if you pass the wrong data or the range [inputOffset,
     * inputOffset + inputLength) that cannot be uncompressed, your JVM might
     * crash due to the access violation exception issued in the native code
     * written in C++. To avoid this type of crash, use
     * {@link #isValidCompressedBuffer(byte[], int, int)} first.
     *
     * @param input input byte array
     * @param inputOffset byte offset in the input byte array
     * @param inputLength byte length of the input data
     * @param output output buffer, MUST be a primitive type array
     * @param outputOffset byte offset in the output buffer
     * @return the byte size of the uncompressed data
     * @throws IOException when failed to uncompress the input data
     */
    public static func rawUncompress(input: Array<UInt8>, inputOffset: UIntNative, inputLength: UIntNative,
        output: Array<UInt8>, outputOffset: UIntNative): Int64 {
        return SnappyNative.rawUncompress(input, inputOffset, inputLength, output, outputOffset)
    }

    /**
     * High-level API for uncompressing the input byte array.
     *
     * @param input
     * @return the uncompressed byte array
     * @throws IOException
     */
    public static func uncompress(input: Array<UInt8>): Array<UInt8> {
        let result = Array<UInt8>(Snappy.uncompressedLength(input)) {_ => 0}
        Snappy.uncompress(input, 0, UIntNative(input.size), result, 0)
        return result
    }

    /**
     * Uncompress the content in the input buffer. The result is dumped to the
     * specified output buffer.
     * <p/>
     * Note that if you pass the wrong data or the range [pos(), limit()) that
     * cannot be uncompressed, your JVM might crash due to the access violation
     * exception issued in the native code written in C++. To avoid this type of
     * crash, use {@link #isValidCompressedBuffer(ByteBuffer)} first.
     *
     * @param compressed buffer[pos() ... limit()) containing the input data
     * @param uncompressed output of the the uncompressed data. It uses buffer[pos()..]
     * @return uncompressed data size
     * @throws IOException when failed to uncompress the given input
     * @throws SnappyError when the input is not a direct buffer
     */
    public static func uncompress(compressed: Array<UInt8>, uncompressed: Array<UInt8>): Int32 {
        var cPos = 0
        var cLen = compressed.size;
        var uPos = 0

        //         pos  limit
        // [ ......UUUUUU.........]
        var decompressedSize = Int32(SnappyNative.rawUncompress(compressed, UIntNative(cPos), UIntNative(cLen),
            uncompressed, UIntNative(uPos)))
        return decompressedSize;
    }

    /**
     * Uncompress the content in the input buffer. The uncompressed data is
     * written to the output buffer.
     * <p/>
     * Note that if you pass the wrong data or the range [inputOffset,
     * inputOffset + inputLength) that cannot be uncompressed, your JVM might
     * crash due to the access violation exception issued in the native code
     * written in C++. To avoid this type of crash, use
     * {@link #isValidCompressedBuffer(byte[], int, int)} first.
     *
     * @param input
     * @param inputOffset
     * @param inputLength
     * @param output
     * @param outputOffset
     * @return the byte size of the uncompressed data
     * @throws IOException
     */
    public static func uncompress(input: Array<UInt8>, inputOffset: UIntNative, inputLength: UIntNative,
        output: Array<UInt8>, outputOffset: UIntNative): Int64 {
        return rawUncompress(input, inputOffset, inputLength, output, outputOffset)
    }

    /**
     * Uncompress the input data as char array
     *
     * @param input
     * @return the uncompressed data
     * @throws IOException
     */
    public static func uncompressCharArray(input: Array<UInt8>): Array<Rune> {
        return uncompressCharArray(input, 0, UIntNative(input.size))
    }

    /**
     * Uncompress the input[offset, .., offset+length) as a char array
     *
     * @param input
     * @param offset
     * @param length
     * @return the uncompressed data
     * @throws IOException
     */
    public static func uncompressCharArray(input: Array<UInt8>, offset: UIntNative, length: UIntNative): Array<Rune> {
        let uncompressedLength = Snappy.uncompressedLength(input, offset, length)
        let result = Array<Rune>(Int64(uncompressedLength / 2) * 4) {_ => r'\u{0000}'}
        let size = SnappyNative.rawUncompress(input, offset, length, result, 0)
        return result[0..Int64(size)]
    }

    /**
     * Uncompress the input as a double array
     *
     * @param input
     * @return the uncompressed data
     * @throws IOException
     */
    public static func uncompressDoubleArray(input: Array<UInt8>): Array<Float64> {
        return uncompressDoubleArray(input, 0, UIntNative(input.size))
    }

    /**
     * Uncompress the input as a double array
     *
     * @param input
     * @param offset
     * @param length
     * @return the uncompressed data
     * @throws IOException
     */
    public static func uncompressDoubleArray(input: Array<UInt8>, offset: UIntNative, length: UIntNative): Array<Float64> {
        let uncompressedLength = Snappy.uncompressedLength(input, offset, length)
        let result = Array<Float64>(Int64(uncompressedLength / 8)) {_ => 0.0}
        SnappyNative.rawUncompress(input, offset, length, result, 0)
        return result
    }

    /**
     * Get the uncompressed byte size of the given compressed input. This
     * operation takes O(1) time.
     *
     * @param input
     * @return uncompressed byte size of the the given input data
     * @throws IOException when failed to uncompress the given input. The error code is
     * {@link SnappyErrorCode#PARSING_ERROR}
     */
    public static func uncompressedLength(input: Array<UInt8>): Int64 {
        return SnappyNative.uncompressedLength(input, 0, UIntNative(input.size))
    }

    /**
     * Get the uncompressed byte size of the given compressed input. This
     * operation takes O(1) time.
     *
     * @param input
     * @param offset
     * @param length
     * @return uncompressed byte size of the the given input data
     * @throws IOException when failed to uncompress the given input. The error code is
     * {@link SnappyErrorCode#PARSING_ERROR}
     */
    public static func uncompressedLength(input: Array<UInt8>, offset: UIntNative, length: UIntNative): Int64 {
        return SnappyNative.uncompressedLength(input, offset, length)
    }

    /**
     * Uncompress the input as a float array
     *
     * @param input
     * @return the uncompressed data
     * @throws IOException
     */
    public static func uncompressFloatArray(input: Array<UInt8>): Array<Float32> {
        return uncompressFloatArray(input, 0, UIntNative(input.size))
    }

    /**
     * Uncompress the input[offset, offset+length) as a float array
     *
     * @param input
     * @param offset
     * @param length
     * @return the uncompressed data
     * @throws IOException
     */
    public static func uncompressFloatArray(input: Array<UInt8>, offset: UIntNative, length: UIntNative): Array<Float32> {
        let uncompressedLength = Snappy.uncompressedLength(input, offset, length)
        let result = Array<Float32>(Int64(uncompressedLength / 4)) {_ => 0.0}
        SnappyNative.rawUncompress(input, offset, length, result, 0)
        return result
    }

    /**
     * Uncompress the input data as an int array
     *
     * @param input
     * @return the uncompressed data
     * @throws IOException
     */
    public static func uncompressIntArray(input: Array<UInt8>): Array<Int32> {
        return uncompressIntArray(input, 0, UIntNative(input.size))
    }

    /**
     * Uncompress the input[offset, offset+length) as an int array
     *
     * @param input
     * @param offset
     * @param length
     * @return the uncompressed data
     * @throws IOException
     */
    public static func uncompressIntArray(input: Array<UInt8>, offset: UIntNative, length: UIntNative): Array<Int32> {
        let uncompressedLength = Snappy.uncompressedLength(input, offset, length)
        let result = Array<Int32>(Int64(uncompressedLength / 4)) {_ => 0}
        SnappyNative.rawUncompress(input, offset, length, result, 0)
        return result
    }

    /**
     * Uncompress the input data as a long array
     *
     * @param input
     * @return the uncompressed data
     * @throws IOException
     */
    public static func uncompressLongArray(input: Array<UInt8>): Array<Int64> {
        return uncompressLongArray(input, 0, UIntNative(input.size))
    }

    /**
     * Uncompress the input[offset, offset+length) as a long array
     *
     * @param input
     * @param offset
     * @param length
     * @return the uncompressed data
     * @throws IOException
     */
    public static func uncompressLongArray(input: Array<UInt8>, offset: UIntNative, length: UIntNative): Array<Int64> {
        let uncompressedLength = Snappy.uncompressedLength(input, offset, length)
        let result = Array<Int64>(Int64(uncompressedLength / 8)) {_ => 0}
        SnappyNative.rawUncompress(input, offset, length, result, 0)
        return result
    }

    /**
     * Uncompress the input as a short array
     *
     * @param input
     * @return the uncompressed data
     * @throws IOException
     */
    public static func uncompressShortArray(input: Array<UInt8>): Array<Int16> {
        return uncompressShortArray(input, 0, UIntNative(input.size))
    }

    /**
     * Uncompress the input[offset, offset+length) as a short array
     *
     * @param input
     * @param offset
     * @param length
     * @return the uncompressed data
     * @throws IOException
     */
    public static func uncompressShortArray(input: Array<UInt8>, offset: UIntNative, length: UIntNative): Array<Int16> {
        let uncompressedLength = Snappy.uncompressedLength(input, offset, length)
        let result = Array<Int16>(Int64(uncompressedLength / 2)) {_ => 0}
        SnappyNative.rawUncompress(input, offset, length, result, 0)
        return result
    }

    /**
     * Uncompress the input as a String
     *
     * @param input
     * @return the uncompressed dasta
     * @throws IOException
     */
    public static func uncompressString(input: Array<UInt8>): String {
        return uncompressString(input, "UTF-8")
    }

    /**
     * Uncompress the input[offset, offset+length) as a String
     *
     * @param input
     * @param offset
     * @param length
     * @return the uncompressed data
     * @throws IOException
     */
    public static func uncompressString(input: Array<UInt8>, offset: UIntNative, length: UIntNative): String {
        return uncompressString(input, offset, length, "UTF-8")
    }

    /**
     * Uncompress the input[offset, offset+length) as a String of the given
     * encoding
     *
     * @param input
     * @param offset
     * @param length
     * @param encoding
     * @return the uncompressed data
     * @throws IOException
     */
    public static func uncompressString(input: Array<UInt8>, offset: UIntNative, length: UIntNative, encoding: String): String {
        let uncompressed = Array<UInt8>(Int64(uncompressedLength(input, offset, length))) {_ => 0}
        uncompress(input, offset, length, uncompressed, 0)

        var charset: ?Charset = Charsets.forName(encoding);
        if (let Some(v) <- charset) {
            let uncompressed = uncompress(input)
            let decoder = v.newDecoder()
            return decoder.decode(uncompressed)
        }
        throw SnappyError(SnappyErrorCode.PARSING_ERROR, "Unsupported Encoding")
    }

    /**
     * Uncompress the input[offset, offset+length) as a String of the given
     * encoding
     *
     * @param input
     * @param offset
     * @param length
     * @param encoding
     * @return the uncompressed data
     * @throws IOException
     */
    public static func uncompressString(input: Array<UInt8>, offset: UIntNative, length: UIntNative, encoding: Charset): String {
        let uncompressed = Array<UInt8>(Int64(uncompressedLength(input, offset, length))) {_ => 0}
        uncompress(input, offset, length, uncompressed, 0)
        let decoder = encoding.newDecoder()
        return decoder.decode(uncompressed)
    }

    /**
     * Uncompress the input as a String of the given encoding
     *
     * @param input
     * @param encoding
     * @return the uncompressed data
     * @throws IOException
     * @throws UnsupportedEncodingException
     */
    public static func uncompressString(input: Array<UInt8>, encoding: String): String {
        var charset: ?Charset = Charsets.forName(encoding);
        if (let Some(v) <- charset) {
            let uncompressed = uncompress(input)
            let decoder = v.newDecoder()
            return decoder.decode(uncompressed)
        }
        throw SnappyError(SnappyErrorCode.PARSING_ERROR, "Unsupported Encoding")
    }

    /**
     * Uncompress the input as a String of the given encoding
     *
     * @param input
     * @param encoding
     * @return the uncompressed data
     * @throws IOException
     */
    public static func uncompressString(input: Array<UInt8>, encoding: Charset): String {
        let uncompressed = uncompress(input)
        let decoder = encoding.newDecoder()
        return decoder.decode(uncompressed)
    }
}
