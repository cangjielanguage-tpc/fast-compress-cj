/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj


public class DefaultBufferAllocator <: BufferAllocator {

    public static var factory: BufferAllocatorFactory = DefaultBufferAllocator_1()

    public func allocate(size: Int64): Array<UInt8> {
        return Array<UInt8>(Int64(size)) { _ => 0 }
    }

    override public func release(_: Array<UInt8>): Unit { }

}

class DefaultBufferAllocator_1 <: BufferAllocatorFactory {

    public var singleton: BufferAllocator = DefaultBufferAllocator()

    public func getBufferAllocator(_: Int64): BufferAllocator {
        return singleton
    }
}