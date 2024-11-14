// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class default_pool_factory_test {
    @TestCase
    public func testSetDefaultPool(): Unit {
        let pool = CachingBufferPool()
        DefaultPoolFactory.setDefaultPool(pool)
        @Assert(true)
    }

    @TestCase
    public func testSetDefaultPool2(): Unit {
        let pool = CachingBufferPool()
        DefaultPoolFactory.setDefaultPool(pool)
        pool.releaseArray(ByteBuffer())
        @Assert(true)
    }

    @TestCase
    public func testSetDefaultPool3(): Unit {
        let pool = CachingBufferPool()
        DefaultPoolFactory.setDefaultPool(pool)
        pool.releaseArray(ByteBuffer([0,1,2,2,2,3,4,5]))
        @Assert(true)
    }

    @TestCase
    public func testSetDefaultPool4(): Unit {
        let pool = CachingBufferPool()
        DefaultPoolFactory.setDefaultPool(pool)
        let pool2 = (DefaultPoolFactory.getDefaultPool() as CachingBufferPool).getOrThrow()
        @Assert(refEq(pool,pool2))
    }

    @TestCase
    public func testSetDefaultPool5(): Unit {
        var buffer = ByteBuffer([99,100,101])
        let pool = CachingBufferPool()
        DefaultPoolFactory.setDefaultPool(pool)
        pool.releaseArray(buffer)
        @Assert(buffer.length,3)
    }
}
