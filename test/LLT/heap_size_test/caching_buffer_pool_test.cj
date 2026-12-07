// DEPENDENCE: ./run_main.py
// EXEC: cjc %import-path %L %l %f --test
// EXEC: python run_main.py 2gb || python3 run_main.py 2gb

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class CachingBufferPoolTest {
    private static let LIST_COUNT = 2048

    @TestCase
    public func testAdjustSize(): Unit {
        var buffer = CachingBufferPool.getInstance()
        buffer.allocateArray(1)
        buffer.allocateArray(1024)
        buffer.allocateArray(2048)
        buffer.allocateArray(3)
        @Assert(true)
    }

    @TestCase
    public func testAdjustSize2(): Unit {
        var buffer = CachingBufferPool.getInstance()
        buffer.allocateArray(1073741824)
        @Assert(true)
    }

    @TestCase
    public func testAdjustSize3(): Unit {
        var buffer = CachingBufferPool.getInstance()
        @AssertThrows(buffer.allocateArray(0))
    }
}
