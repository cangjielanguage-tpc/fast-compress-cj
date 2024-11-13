/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

import std.io.ByteBuffer

public interface BufferPool {
    /**
     * Returns a {@code byte[]} of <i>size</i> or greater length.
     * @param size The minimum size array required. Must be {@code >= 0}.
     * @return A {@code byte[]} with length of at least <i>size</i>.
     * @see #releaseArray(byte[])
     */
    func allocateArray(size: Int32): ByteBuffer

    /**
     * Returns instance to pool for potential future reuse.
     * <p>
     * Must not be returned more than 1 time. Must not be used by caller after return.
     * </p>
     * @param buffer Instance to return to pool. Must not be {@code null}.
     * Must not be returned more than 1 time. Must not be used by caller after return.
     */
    func releaseArray(buffer: ByteBuffer): Unit
}