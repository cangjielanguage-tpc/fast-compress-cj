/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

import std.io.ByteBuffer
import std.io.IOException
import std.collection.concurrent.ConcurrentHashMap
import std.collection.concurrent.BlockingQueue

public open class CachingBufferPool <: BufferPool {
    private static let ARRAY_FUNCTION: CachingBufferPool_IntFunction<ByteBuffer> = CachingBufferPool_1()

    private static let INSTANCE = CachingBufferPool()

    private let bytes: ConcurrentHashMap<Int32, BlockingQueue<ByteBuffer>> = ConcurrentHashMap<Int32, BlockingQueue<ByteBuffer>>(
        )

    private let buffers: ConcurrentHashMap<Int32, BlockingQueue<ByteBuffer>> = ConcurrentHashMap<Int32, BlockingQueue<ByteBuffer>>(
        )

    /**
     * Returns instance of {@link CachingBufferPool} for using cached buffers.
     * @return instance of {@link CachingBufferPool} for using cached buffers.
     */
    public static func getInstance(): BufferPool {
        return INSTANCE
    }

    public open override func allocateArray(size: Int32): ByteBuffer {
        if (size <= 0) {
            throw IllegalArgumentException("size is invalid: ${size}")
        }
        return getOrCreate(size, bytes, ARRAY_FUNCTION)
    }

    public open override func releaseArray(buffer: ByteBuffer): Unit {
        returnValue(buffer, Int32(buffer.length), bytes)
    }

    private static func getOrCreate<E>(size: Int32, map: ConcurrentHashMap<Int32, BlockingQueue<ByteBuffer>>,
        creator: CachingBufferPool_IntFunction<E>): E {
        if (!(size > 0)) {
            throw IOException("buffer size < 0")
        }
        let adjustedSize = adjustSize(size)
        optimisticGetEntry(adjustedSize, map)
        return creator.create(adjustedSize)
    }

    static func adjustSize(size: Int32): Int32 {
        if (!(size > 0)) {
            throw IllegalArgumentException("size < 0")
        }
        match (Int32.numberOfLeadingZeros(size)) {
            case 1 | 2 => return if (size <= 1610612736) {
                roundToPowers(size, 27)
            } else {
                Int32.Max
            }
            case 3 | 4 => return roundToPowers(size, 24)
            case 5 | 6 | 7 => return roundToPowers(size, 22)
            case 8 | 9 | 10 => return roundToPowers(size, 19)
            case 11 | 12 => return roundToPowers(size, 17)
            case 13 | 14 | 15 | 16 => return roundToPowers(size, 14)
            case 17 | 18 | 19 => return roundToPowers(size, 11)
            case _ => return 4 * 1024
        }
    }

    private static func roundToPowers(number: Int32, bits: Int32): Int32 {
        let mask = Int32((((2147483647 >> bits)) << bits))
        let floor = number & mask
        return if (floor == number) {
            number
        } else {
            floor + ((1 << bits))
        }
    }

    private static func optimisticGetEntry(key: Int32, map: ConcurrentHashMap<Int32, BlockingQueue<ByteBuffer>>): BlockingQueue<ByteBuffer> {
        var val = map.get(key)
        if (val.isNone()) {
            map.putIfAbsent(key, BlockingQueue<ByteBuffer>())
            val = map.get(key) ?? None
        }
        return val.getOrThrow()
    }

    private static func returnValue<E>(_: E, size: Int32, map: ConcurrentHashMap<Int32, BlockingQueue<ByteBuffer>>): Unit {
        let queue = map.get(size)
        if (let Some(v) <- queue) {
            // v.addFirst(SoftReference(value))
            // var entry: Array<Byte>
            // var lastEmpty = true
            // while (lastEmpty && (match (0) { case _ => entry = queue.peekLast(); entry }).isSome()) {
            //     if (entry.get().isNone()) {
            //         queue.removeLastOccurrence(castOrThrow<SoftReference<E>, Object>(entry))
            //     } else {
            //         lastEmpty = false
            //     }
            // }
        }
    }
}

interface CachingBufferPool_IntFunction<E> {
    func create(size: Int32): E
}

open class CachingBufferPool_1 <: CachingBufferPool_IntFunction<ByteBuffer> & Equatable<CachingBufferPool_1> {
    public open override func create(size: Int32): ByteBuffer {
        return ByteBuffer(Int64(size))
    }

    public operator func ==(that: CachingBufferPool_1): Bool {
        return refEq(this, that)
    }

    public operator func !=(that: CachingBufferPool_1): Bool {
        return !(this == that)
    }
}

open class CachingBufferPool_2 <: CachingBufferPool_IntFunction<ByteBuffer> & Equatable<CachingBufferPool_2> {
    public open override func create(size: Int32): ByteBuffer {
        return ByteBuffer(Int64(size))
    }

    public operator func ==(that: CachingBufferPool_2): Bool {
        return refEq(this, that)
    }

    public operator func !=(that: CachingBufferPool_2): Bool {
        return !(this == that)
    }
}

extend Int32 {
    public static func numberOfLeadingZeros(m: Int32): Int32 {
        // HD, Count leading 0's
        var i = m
        if (i <= 0) {
            if (i == 0) {
                return 32
            }
            return 0
        }
        var n: Int32 = 31;
        if (i >= 1 << 16) {
            n -= 16
            i >>= 16
        }
        if (i >= 1 << 8) {
            n -= 8
            i >>= 8
        }
        if (i >= 1 << 4) {
            n -= 4
            i >>= 4
        }
        if (i >= 1 << 2) {
            n -= 2
            i >>= 2
        }
        return n - (i >> 1);
    }
}
