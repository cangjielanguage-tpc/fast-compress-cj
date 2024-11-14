// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class snappy_codec_test {
    static let MAGIC_HEADER: Array<UInt8> = [130, UInt8(UInt32(r'S')), UInt8(UInt32(r'N')), UInt8(UInt32(r'A')),
        UInt8(UInt32(r'P')), UInt8(UInt32(r'P')), UInt8(UInt32(r'Y')), 0]

    @TestCase
    public func testWriteHeader(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        @Assert(n, 16)
    }

    @TestCase
    public func testWriteHeadersize(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr.size, 16)
    }

    @TestCase
    public func testWriteHeader0(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr[0], 130)
    }

    @TestCase
    public func testWriteHeader1(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr[1], 83)
    }

    @TestCase
    public func testWriteHeader2(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr[2], 78)
    }

    @TestCase
    public func testWriteHeader3(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr[3], 65)
    }

    @TestCase
    public func testWriteHeader4(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr[4], 80)
    }

    @TestCase
    public func testWriteHeader5(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr[5], 80)
    }

    @TestCase
    public func testWriteHeader6(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr[6], 89)
    }

    @TestCase
    public func testWriteHeader7(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr[7], 0)
    }

    @TestCase
    public func testWriteHeader8(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr[8], 0)
    }

    @TestCase
    public func testWriteHeader9(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr[9], 0)
    }

    @TestCase
    public func testWriteHeader10(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr[10], 0)
    }

    @TestCase
    public func testWriteHeader11(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr[11], 1)
    }

    @TestCase
    public func testWriteHeader12(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr[12], 0)
    }

    @TestCase
    public func testWriteHeader13(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr[13], 0)
    }

    @TestCase
    public func testWriteHeader14(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr[14], 0)
    }

    @TestCase
    public func testWriteHeader15(): Unit {
        let out = ByteBuffer()
        let codec = SnappyCodec.currentHeader
        let n = codec.writeHeader(out)
        let arr = out.bytes()
        @Assert(arr[15], 1)
    }

    @TestCase
    public func testMagicHeaderPrefix01(): Unit {
        var flag = 1
        try {
            SnappyCodec.hasMagicHeaderPrefix(MAGIC_HEADER)
        } catch (e: Exception) {
            flag = 0
        }
        @Assert(flag, 1)
    }

    @TestCase
    public func testMagicHeaderPrefix02(): Unit {
        var flag = 1
        try {
            SnappyCodec.hasMagicHeaderPrefix([UInt8(UInt32(r'S')), UInt8(UInt32(r'N')), UInt8(UInt32(r'A')), UInt8(UInt32(r'P')), UInt8(UInt32(r'P')), UInt8(UInt32(r'Y')), 0])
        } catch (e: Exception) {
            flag = 0
        }
        @Assert(flag, 1)
    }

    @TestCase
    public func testMagicHeaderPrefix03(): Unit {
        var flag = 0
        try {
            SnappyCodec.hasMagicHeaderPrefix([UInt8(UInt32(r'S')), UInt8(UInt32(r'N')), UInt8(UInt32(r'A')), UInt8(UInt32(r'P')), UInt8(UInt32(r'P')), UInt8(UInt32(r'Y')), 1])
        } catch (e: Exception) {
            flag = 1
        }
        @Assert(flag, 0)
    }

    @TestCase
    public func testMagicHeaderPrefix04(): Unit {
        var flag = 0
        try {
            SnappyCodec.hasMagicHeaderPrefix([UInt8(UInt32(r'S')), UInt8(UInt32(r'N')), UInt8(UInt32(r'A')), UInt8(UInt32(r'P')), UInt8(UInt32(r'P')), UInt8(UInt32(r'Y')), 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 163, 164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 175, 176, 177, 178, 179, 180, 181, 182, 183, 184, 185, 186, 187, 188, 189, 190, 191, 192, 193, 194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 207, 208, 209, 210, 211, 212, 213, 214, 215, 216, 217, 218, 219, 220, 221, 222, 223, 224, 225, 226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238, 239, 240, 241, 242, 243, 244, 245, 246, 247, 248, 249, 250, 251, 252, 253, 254, 255])
        } catch (e: Exception) {
            flag = 1
        }
        @Assert(flag, 0)
    }

}
