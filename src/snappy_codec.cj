/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

import std.io.InputStream
import std.io.OutputStream
import std.io.ByteBuffer
import std.io.IOException

public open class SnappyCodec {
    static let MAGIC_HEADER: Array<UInt8> = [130, UInt8(UInt32(r'S')), UInt8(UInt32(r'N')), UInt8(UInt32(r'A')), UInt8(UInt32(r'P')), UInt8(UInt32(r'P')), UInt8(UInt32(r'Y')), 0]

    public static let MAGIC_LEN = Int32(MAGIC_HEADER.size)

    public static let HEADER_SIZE = MAGIC_LEN + 8

    public static let MAGIC_HEADER_HEAD = SnappyOutputStream.readInt(MAGIC_HEADER, 0)

    public static let DEFAULT_VERSION: Int32 = 1

    public static let MINIMUM_COMPATIBLE_VERSION: Int32 = 1

    public static let currentHeader = SnappyCodec(MAGIC_HEADER, DEFAULT_VERSION, MINIMUM_COMPATIBLE_VERSION)

    public let magic: Array<UInt8>

    public let version: Int32

    public let compatibleVersion: Int32

    private let headerArray: Array<UInt8>

    private init(magic: Array<UInt8>, version: Int32, compatibleVersion: Int32) {
        this.magic = magic
        this.version = version
        this.compatibleVersion = compatibleVersion
        let header = ByteBuffer(Int64(HEADER_SIZE))
        try {
            header.write(magic[0..Int64(MAGIC_LEN)])
            header.write(UInt8(version >> 24))
            header.write(UInt8(version >> 16))
            header.write(UInt8(version >> 8))
            header.write(UInt8(version >> 0))
            header.write(UInt8(compatibleVersion >> 24))
            header.write(UInt8(compatibleVersion >> 16))
            header.write(UInt8(compatibleVersion >> 8))
            header.write(UInt8(compatibleVersion >> 0))
        } catch (e: IOException) {
            throw IOException("SnappyCodec decode failed")
        }
        headerArray = header.bytes()
    }

    public static func getMagicHeader(): Array<UInt8> {
        return MAGIC_HEADER.clone()
    }

    public open func toString(): String {
        return "version:${version}, compatible version:${compatibleVersion}"
    }

    public static func headerSize(): Int32 {
        return HEADER_SIZE
    }

    public open func writeHeader(dst: Array<UInt8>, dstOffset: Int32): Int32 {
        headerArray.copyTo(dst,0,Int64(dstOffset),headerArray.size)
        return Int32(headerArray.size)
    }

    public open func writeHeader(out: OutputStream): Int32 {
        out.write(headerArray)
        return Int32(headerArray.size)
    }

    public open func isValidMagicHeader(): Bool {
        MAGIC_HEADER == magic
    }

    public static func hasMagicHeaderPrefix(b: Array<UInt8>): Bool {
        let limit = min(MAGIC_LEN, Int32(b.size))
        var i: Int32 = 0
        while (i < limit) {
            if (b[Int64(i)] != MAGIC_HEADER[Int64(i)]) {
                return false
            }
            i++
        }
        return true
    }

    public static func readHeader(input: InputStream): SnappyCodec {
        let magic = Array<UInt8>(Int64(MAGIC_LEN)) { _ => 0 }
        let version: Int32
        let compatibleVersion: Int32
        let temp = Array<UInt8>(4) { _ => 0 }
        input.read(magic)

        input.read(temp)
        version = readInt(temp)
        input.read(temp)
        compatibleVersion = readInt(temp)
        return SnappyCodec(magic, version, compatibleVersion)
    }

    private static func readInt(arr: Array<UInt8>): Int32 {
        var ch1 = Int32(arr[0])
        var ch2 = Int32(arr[1])
        var ch3 = Int32(arr[2])
        var ch4 = Int32(arr[3])
        return ((ch1 << 24) + (ch2 << 16) + (ch3 << 8) + (ch4 << 0));
    }
}