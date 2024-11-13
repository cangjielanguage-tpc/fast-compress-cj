/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

import std.io.ByteBuffer

open class SnappyFramed {
    public static let COMPRESSED_DATA_FLAG = 0

    public static let UNCOMPRESSED_DATA_FLAG = 1

    public static let STREAM_IDENTIFIER_FLAG = 255

    private static let MASK_DELTA: Int32 = -1568478504

    private static let CHECKSUM_SUPPLIER: PureJavaCrc32C = PureJavaCrc32C()

    public static let HEADER_BYTES: Array<UInt8> = [UInt8(STREAM_IDENTIFIER_FLAG), 6, 0, 0, 115, 78, 97, 80, 112, 89]

    public static func getCRC32C(): PureJavaCrc32C {
        return CHECKSUM_SUPPLIER
    }

    /**
     * Checksums are not stored directly, but masked, as checksumming data and
     * then its own checksum can be problematic. The masking is the same as used
     * in Apache Hadoop: Rotate the checksum by 15 bits, then add the constant
     * 0xa282ead8 (using wraparound as normal for unsigned integers). This is
     * equivalent to the following C code:
     * <p/>
     * <pre>
     * uint32_t mask_checksum(uint32_t x) {
     *     return ((x >> 15) | (x << 17)) + 0xa282ead8;
     * }
     * </pre>
     */
    @OverflowWrapping
    public static func maskedCrc32c(crc32c: PureJavaCrc32C, data: Array<UInt8>, offset: Int32, length: Int32): Int32 {
        crc32c.reset()
        crc32c.update(data, offset, length)
        return mask(Int32(crc32c.getValue()))
    }

    @OverflowWrapping
    public static func mask(crc: Int32): Int32 {
        return (((crc >> 15) & 0x0001FFFF) | (crc << 17)) + MASK_DELTA
    }

    static func readBytes(source: ByteBuffer, dest: Array<UInt8>): Int32 {
        var lastRead = source.read(dest)
        return Int32(lastRead)
    }

    static func skip(source: ByteBuffer, skip: Int32, _: Array<Byte>): Int32 {
        if (skip <= 0) {
            return 0
        }
        var toSkip = skip
        var skipped = 0
        skipped = source.read(Array<UInt8>(Int64(toSkip)) {_ => 0})
        return Int32(skipped)
    }
}
