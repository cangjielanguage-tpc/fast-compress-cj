// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class cached_buffer_allocator_test {
    @TestCase
    public func testCachedBufferAllocator(): Unit {
        let allocator = CachedBufferAllocator.getAllocator(1024)
        let buf1 = allocator.allocate(1024)
        let buf2 = allocator.allocate(2048)
        let buf3 = allocator.allocate(4096)
        @Assert(buf1.size, 1024)
        @Assert(buf2.size, 2048)
        @Assert(buf3.size, 4096)
    }

    @TestCase
    public func testCachedBufferAllocator2(): Unit {
        let allocator = CachedBufferAllocator.getAllocator(1024)
        let buf1 = allocator.allocate(1024)
        allocator.release(buf1)
        @Assert(buf1.size, 1024)
    }

    @TestCase
    public func testCachedBufferAllocator3(): Unit {
        let allocator = CachedBufferAllocator.getAllocator(1024)
        let buf1 = allocator.allocate(0)
        @Assert(buf1.size, 1024)
    }

    @TestCase
    public func testCachedBufferAllocator4(): Unit {
        let allocator = CachedBufferAllocator.getAllocator(0)
        let buf1 = allocator.allocate(0)
        @Assert(buf1.size, 0)
    }

    @TestCase
    public func testCachedBufferAllocator5(): Unit {
        let allocator = CachedBufferAllocator.getAllocator(0)
        let buf1 = allocator.allocate(2048)
        @Assert(buf1.size, 2048)
    }

    @TestCase
    public func testCachedBufferAllocator6(): Unit {
        let allocator = CachedBufferAllocator.getAllocator(-1)
        @AssertThrows(allocator.allocate(-1))
    }
}
