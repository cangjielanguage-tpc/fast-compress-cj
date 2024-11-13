/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj


public class DefaultPoolFactory {

    public static let DISABLE_CACHING_PROPERTY = "org.xerial.snappy.pool.disable"

     private static var defaultPool: BufferPool = QuiescentBufferPool()

    /**
     * @return The default instance to use.
     */
    public static func getDefaultPool(): BufferPool {
        return defaultPool
    }

    /**
     * Sets the default instance to use.
     * @param pool The default instance to use. Must not be {@code null}.
     * @see #getDefaultPool()
     */
    public static func setDefaultPool(pool: BufferPool): Unit {
        defaultPool = pool
    }
}