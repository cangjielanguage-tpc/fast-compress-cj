/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj


public open class BitShuffleType <: Enum<BitShuffleType> {
    public static let BYTE = BitShuffleType("BYTE", 0, 1)

    public static let SHORT = BitShuffleType("SHORT", 1, 2)

    public static let INT = BitShuffleType("INT", 2, 4)

    public static let LONG = BitShuffleType("LONG", 3, 8)

    public static let FLOAT = BitShuffleType("FLOAT", 4, 4)

    public static let DOUBLE = BitShuffleType("DOUBLE", 5, 8)

    private static func _values(): Array<BitShuffleType> {
        return [BitShuffleType.BYTE, BitShuffleType.SHORT, BitShuffleType.INT, BitShuffleType.LONG, BitShuffleType.FLOAT, BitShuffleType.DOUBLE]
    }

    private static let _VALUES = BitShuffleType._values()

    public static func values(): Array<BitShuffleType> {
        return _VALUES.clone()
    }

    public let id: Int32

    private init(_enum_name: String, _enum_ordinal: Int32, id: Int32) {
        super(_enum_name, _enum_ordinal)
        this.id = id
    }

    public open func getTypeSize(): Int32 {
        return id
    }
}