/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package snappy4cj

public open class SnappyError <: Exception {
    public let errorCode: SnappyErrorCode

    public init(code: SnappyErrorCode) {
        super()
        this.errorCode = code
    }

    public init(code: SnappyErrorCode, e: Exception) {
        super(e.message)
        this.errorCode = code
    }

    public init(code: SnappyErrorCode, message: String) {
        super(message)
        this.errorCode = code
    }

    public open func getMessage(): String {
        return "[${errorCode.name}] ${super.message}"
    }

    public override func getClassName(): String {
        return "SnappyError"
    }
}
