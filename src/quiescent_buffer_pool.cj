/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

import std.io.ByteBuffer

public open class QuiescentBufferPool <: BufferPool {
    private static let INSTANCE = QuiescentBufferPool()

    /**
     * @return Instance of {@link BufferPool} which does no caching/reuse of instances.
     */
    public static func getInstance(): BufferPool {
        return INSTANCE
    }

    public open override func allocateArray(size: Int32): ByteBuffer {
        return ByteBuffer(Int64(size))
    }

    public open override func releaseArray(_: ByteBuffer): Unit {}
}
