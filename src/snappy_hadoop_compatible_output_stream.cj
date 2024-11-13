/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

import std.io.OutputStream

public class SnappyHadoopCompatibleOutputStream <: SnappyOutputStream {
    public init(out: OutputStream) {
        this(out, DEFAULT_BLOCK_SIZE)
    }

    public init(out: OutputStream, blockSize: Int64) {
        super(out, blockSize, CachedBufferAllocator.getBufferAllocatorFactory())
    }

    override protected func writeHeader(): Int32 {
        return 0
    }

    override protected func writeBlockPreemble(): Unit {
        writeCurrentDataSize()
    }
}