// DEPENDENCE: ../resource/alice29.txt
// DEPENDENCE: ../resource/testdata/calgary/paper6
// DEPENDENCE: ./run_main.py
// EXEC: cjc %import-path %L %l %f --test
// EXEC: python run_main.py 8GB || python3 run_main.py 8GB

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import std.fs.*
import snappy4cj.*

@Test
public class SnappyHadoopCompatibleOutputStreamTest {
    @TestCase
    public func test(): Unit {
        let buf = ByteBuffer()
        let sout = SnappyHadoopCompatibleOutputStream(buf)
        let input = ByteBuffer([99,100])
        let orig = ByteBuffer()
        let tmp = Array<UInt8>(1024) {_ => 0}
        var readBytes = 0
        while ((match (0) {
                case _ =>
                    readBytes = (input.read(tmp))
                    readBytes
            }) != 0) {
            sout.write(tmp[0..readBytes])
            orig.write(tmp[0..readBytes])
        }
        sout.flush()
        orig.flush()
        let compressedSize = Int32(buf.length)
        let decompressed = ByteBuffer()
        let compressed: Array<UInt8> = buf.bytes()
        @Assert(compressed, [0u8,0,0,2,0,0,0,4,2,4,99,100])
    }
}