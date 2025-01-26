/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

import std.collection.HashMap
import std.sync.*
import std.collection.concurrent.BlockingQueue

public open class CachedBufferAllocator <: BufferAllocator {
    private static var factory: BufferAllocatorFactory = CachedBufferAllocator_1()

    public static func setBufferAllocatorFactory(factory: BufferAllocatorFactory): Unit {
        CachedBufferAllocator.factory = factory
    }

    public static func getBufferAllocatorFactory(): BufferAllocatorFactory {
        return factory
    }

    /**
     * Use SoftReference so that having this queueTable does not prevent the GC of CachedBufferAllocator instances
     */
    private static let queueTable: HashMap<Int64, CachedBufferAllocator> = HashMap<Int64, CachedBufferAllocator>()

    private let bufferSize: Int64

    private let bufferQueue: BlockingQueue<Array<UInt8>>

    public init(bufferSize: Int64) {
        this.bufferSize = bufferSize
        this.bufferQueue = BlockingQueue<Array<UInt8>>()
    }

    public static func getAllocator(bufferSize: Int64): CachedBufferAllocator {
        synchronized(GeneratedStaticLockObject) {
            var result: ?CachedBufferAllocator = None
            if (queueTable.contains(bufferSize)) {
                result = queueTable.get(bufferSize)
            }
            if (result.isNone()) {
                result = CachedBufferAllocator(bufferSize)
                queueTable.add(bufferSize, (result.getOrThrow()))
            }
            return result.getOrThrow()
        }
    }

    public open func allocate(size: Int64): Array<UInt8> {
        synchronized(getMonitor()) {
            if (bufferQueue.size == 0) {
                return Array<UInt8>(Int64(size)) {_ => 0}
            } else {
                return bufferQueue.dequeue()
            }
        }
    }

    public open override func release(buffer: Array<UInt8>): Unit {
        synchronized(getMonitor()) {
            bufferQueue.enqueue(buffer)
        }
    }

    private let GeneratedLockObject = Monitor()

    private func getMonitor(): Monitor {
        return GeneratedLockObject
    }

    private static let GeneratedStaticLockObject = Monitor()
}

class CachedBufferAllocator_1 <: BufferAllocatorFactory {
    public func getBufferAllocator(bufferSize: Int64): BufferAllocator {
        return CachedBufferAllocator.getAllocator(bufferSize)
    }
}
