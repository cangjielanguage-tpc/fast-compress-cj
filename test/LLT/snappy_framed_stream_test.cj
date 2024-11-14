// DEPENDENCE: ./resource/alice29.txt
// DEPENDENCE: ./resource/testdata/calgary/paper6
// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import std.fs.*
import snappy4cj.*
import std.random.*

@Test
public class SnappyFramedStreamTest {
    public static let HEADER_BYTES: Array<UInt8> = [UInt8(255), 6, 0, 0, 115, 78, 97, 80, 112, 89]
    public static let COMPRESSED_DATA_FLAG: Int32 = 0x00;

    /**
     * @throws IOException
     */
    protected func createOutputStream(target: ByteBuffer) {
        return SnappyFramedOutputStream(target);
    }

    /**
     * {@inheritDoc}
     *
     * @throws IOException
     */
    protected func createInputStream(
        source: ByteBuffer,
        verifyCheckSums: Bool
    ) {
        return SnappyFramedInputStream(source, verifyCheckSums);
    }

    protected func getMarkerFrame() {
        return HEADER_BYTES;
    }

    @TestCase
    public func testSimple() {
        var original = "aaaaaaaaaaaabbbbbbbaaaaaa".toArray();

        var compressed = compress(original);
        var uncompressed = uncompress(compressed);
        @Assert(uncompressed, original)
        // 10 byte stream header, 4 byte block header, 4 byte crc, 19 bytes
        @Assert(compressed.size, 37)

        // // stream header
        @Assert(compressed[0..10], HEADER_BYTES)

        // // flag: compressed
        @Assert(toInt(compressed[10]), 0x00)

        // length: 23 = 0x000017
        @Assert(toInt(compressed[11]), 0x17)
        @Assert(toInt(compressed[12]), 0x00)
        @Assert(toInt(compressed[13]), 0x00)
    }

    @TestCase
    public func testSimple2() {
        var out = ByteBuffer();
        var snappyOut = createOutputStream(out);
        snappyOut.write(12);
        snappyOut.close();
        var compressed = out.bytes();

        var input = SnappyFramedInputStream(ByteBuffer(compressed), true)
        @Assert(input.read(),12i32)
        input.close()
    }

    @TestCase
    public func testUncompressable() {
        let m: Random = Random()
        var random = Array<Byte>(5000) {_ => 0}
        m.nextUInt8s(random)
        //var crc32c = maskedCrc32c(random);

        var compressed = compress(random);
        var uncompressed = uncompress(compressed);
        @Assert(uncompressed, random)
        @Assert(compressed.size, random.size + 10 + 4 + 4)

        // flag: uncompressed
        @Assert(toInt(compressed[10]), 1)

        // length: 5004 = 0x138c
        @Assert(toInt(compressed[13]), 0x00)
        @Assert(toInt(compressed[12]), 0x13)
        @Assert(toInt(compressed[11]), 0x8c)
    }

    @TestCase
    public func testEmptyCompression() {
        var empty = Array<Byte>()
        @Assert(compress(empty), HEADER_BYTES)
        @Assert(uncompress(HEADER_BYTES), empty)
    }

    @TestCase
    public func testTransferFrom_InputStream() {
        let m: Random = Random()
        var random = Array<Byte>(10000) {_ => 0}
        m.nextUInt8s(random)

        let baos = ByteBuffer(random.size);
        let sfos = SnappyFramedOutputStream(baos);

        sfos.transferFrom(ByteBuffer(random));

        sfos.close();

        let uncompressed = uncompress(baos.bytes());

        @Assert(random, uncompressed)
    }

    @TestCase
    public func testTransferFrom_InputStream2() {
        let m: Random = Random()
        var random = Array<Byte>(10000) {_ => 0}
        m.nextUInt8s(random)

        let baos = ByteBuffer(random.size);
        let sfos = SnappyFramedOutputStream(baos);

        sfos.transferFrom(BufferedInputStream<ByteBuffer>(ByteBuffer(random)));

        sfos.close();

        let uncompressed = uncompress(baos.bytes());

        @Assert(random, uncompressed)
    }

    @TestCase
    public func testTransferTo_OutputStream() {
        let m: Random = Random()
        var random = Array<Byte>(1000) {_ => 12}

        var compressed = compress(random);
        var sfis = SnappyFramedInputStream(ByteBuffer(compressed));

        var baos = ByteBuffer(random.size);
        sfis.transferTo(baos);

        @Assert(random, baos.bytes())
    }

    protected func compress(original: Array<Byte>): Array<Byte> {
        var out = ByteBuffer();
        var snappyOut = createOutputStream(out);
        snappyOut.write(original);
        snappyOut.close();
        return out.bytes();
    }

    protected func uncompress(compressed: Array<Byte>): Array<Byte> {
        return toByteArray(
            createInputStream(
                ByteBuffer(compressed),
                true
            )
        );
    }

    private static func toByteArray(createInputStream: InputStream): Array<Byte> {
        let baos = ByteBuffer(64 * 1024);

        let buffer = Array<UInt8>(8 * 1024) {_ => 0}
        var read = 0
        while (true) {
            read = (createInputStream.read(buffer))
            if (read < 0) {
                break
            }
            baos.write(buffer[0..read])
            if (read < 8 * 1024) {
                break
            }
        }
        return baos.bytes();
    }

    static func toInt(value: Byte) {
        return value & 255;
    }
}
