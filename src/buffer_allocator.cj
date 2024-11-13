/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

public interface BufferAllocator {
    func allocate(size: Int64): Array<UInt8>

    func release(buffer: Array<UInt8>): Unit
}