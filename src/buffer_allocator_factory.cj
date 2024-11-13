/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

public interface BufferAllocatorFactory {
    func getBufferAllocator(minSize: Int64): BufferAllocator
}