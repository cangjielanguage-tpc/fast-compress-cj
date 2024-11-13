/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights reserved.
 */

package snappy4cj

public class SnappyErrorCode <: Enum<SnappyErrorCode> {
    public static let UNKNOWN = SnappyErrorCode("UNKNOWN", 0, 0)

    public static let FAILED_TO_LOAD_NATIVE_LIBRARY = SnappyErrorCode("FAILED_TO_LOAD_NATIVE_LIBRARY", 1, 1)

    public static let PARSING_ERROR = SnappyErrorCode("PARSING_ERROR", 2, 2)

    public static let NOT_A_DIRECT_BUFFER = SnappyErrorCode("NOT_A_DIRECT_BUFFER", 3, 3)

    public static let OUT_OF_MEMORY = SnappyErrorCode("OUT_OF_MEMORY", 4, 4)

    public static let FAILED_TO_UNCOMPRESS = SnappyErrorCode("FAILED_TO_UNCOMPRESS", 5, 5)

    public static let EMPTY_INPUT = SnappyErrorCode("EMPTY_INPUT", 6, 6)

    public static let INCOMPATIBLE_VERSION = SnappyErrorCode("INCOMPATIBLE_VERSION", 7, 7)

    public static let INVALID_CHUNK_SIZE = SnappyErrorCode("INVALID_CHUNK_SIZE", 8, 8)

    public static let UNSUPPORTED_PLATFORM = SnappyErrorCode("UNSUPPORTED_PLATFORM", 9, 9)

    public static let TOO_LARGE_INPUT = SnappyErrorCode("TOO_LARGE_INPUT", 10, 10)

    private static func _values(): Array<SnappyErrorCode> {
        return [SnappyErrorCode.UNKNOWN, SnappyErrorCode.FAILED_TO_LOAD_NATIVE_LIBRARY, SnappyErrorCode.PARSING_ERROR,
            SnappyErrorCode.NOT_A_DIRECT_BUFFER, SnappyErrorCode.OUT_OF_MEMORY, SnappyErrorCode.FAILED_TO_UNCOMPRESS,
            SnappyErrorCode.EMPTY_INPUT, SnappyErrorCode.INCOMPATIBLE_VERSION, SnappyErrorCode.INVALID_CHUNK_SIZE,
            SnappyErrorCode.UNSUPPORTED_PLATFORM, SnappyErrorCode.TOO_LARGE_INPUT]
    }

    private static let _VALUES = SnappyErrorCode._values()

    public static func values(): Array<SnappyErrorCode> {
        return _VALUES.clone()
    }

    public let id: Int32

    private init(_enum_name: String, _enum_ordinal: Int32, id: Int32) {
        super(_enum_name, _enum_ordinal)
        this.id = id
    }

    public static func getErrorCode(id: Int32): SnappyErrorCode {
        for (code in SnappyErrorCode.values()) {
            if (code.id == id) {
                return code
            }
        }
        return UNKNOWN
    }

    public static func getErrorMessage(id: Int32): String {
        return getErrorCode(id).name
    }
}

public abstract class Enum<E> <: Equatable<E> & Hashable & ToString where E <: Enum<E> {
    private let name_value: String
    private let ordinal_value: Int32

    protected init(name: String, ordinal: Int32) {
        this.name_value = name
        this.ordinal_value = ordinal
    }

    public prop name: String {
        get() {
            name_value
        }
    }

    public prop ordinal: Int32 {
        get() {
            ordinal_value
        }
    }

    public open func compare(rhs: E): Ordering {
        this.ordinal.compare(rhs.ordinal)
    }

    public open func hashCode(): Int64 {
        ordinal_value.hashCode()
    }

    public open func toString(): String {
        name_value
    }

    public open operator func ==(that: E): Bool {
        refEq(this, that)
    }

    public open operator func !=(that: E): Bool {
        !(this == that)
    }
}
