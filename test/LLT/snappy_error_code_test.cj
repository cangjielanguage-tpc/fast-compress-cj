// EXEC: cjc %import-path %L %l %f --test  
// EXEC: ./main

import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*
import snappy4cj.*

@Test
public class snappy_error_code_test {
    @TestCase
    public func test01(): Unit {
        let e: SnappyErrorCode = SnappyErrorCode.getErrorCode(0)
        @Assert(e, SnappyErrorCode.UNKNOWN)
        let e1: SnappyErrorCode = SnappyErrorCode.getErrorCode(1)
        @Assert(e1, SnappyErrorCode.FAILED_TO_LOAD_NATIVE_LIBRARY)
        let e2: SnappyErrorCode = SnappyErrorCode.getErrorCode(2)
        @Assert(e2, SnappyErrorCode.PARSING_ERROR)
        let e3: SnappyErrorCode = SnappyErrorCode.getErrorCode(3)
        @Assert(e3, SnappyErrorCode.NOT_A_DIRECT_BUFFER)
        let e4: SnappyErrorCode = SnappyErrorCode.getErrorCode(4)
        @Assert(e4, SnappyErrorCode.OUT_OF_MEMORY)
        let e5: SnappyErrorCode = SnappyErrorCode.getErrorCode(5)
        @Assert(e5, SnappyErrorCode.FAILED_TO_UNCOMPRESS)
        let e6: SnappyErrorCode = SnappyErrorCode.getErrorCode(6)
        @Assert(e6, SnappyErrorCode.EMPTY_INPUT)
        let e7: SnappyErrorCode = SnappyErrorCode.getErrorCode(7)
        @Assert(e7, SnappyErrorCode.INCOMPATIBLE_VERSION)
        let e8: SnappyErrorCode = SnappyErrorCode.getErrorCode(8)
        @Assert(e8, SnappyErrorCode.INVALID_CHUNK_SIZE)
        let e9: SnappyErrorCode = SnappyErrorCode.getErrorCode(9)
        @Assert(e9, SnappyErrorCode.UNSUPPORTED_PLATFORM)
        let e10: SnappyErrorCode = SnappyErrorCode.getErrorCode(10)
        @Assert(e10, SnappyErrorCode.TOO_LARGE_INPUT)
        var flag = 1
        var code = SnappyErrorCode.getErrorCode(100)
        @Assert(code, SnappyErrorCode.UNKNOWN)

        @Assert(flag, 1)
    }

    @TestCase
    public func test02(): Unit {
        let e: SnappyErrorCode = SnappyErrorCode.getErrorCode(0)
        e.hashCode()
        e.compare(SnappyErrorCode.getErrorCode(0))
        @Assert("UNKNOWN", SnappyErrorCode.UNKNOWN.toString())
    }

    @TestCase
    public func test03(): Unit {
        let e = SnappyErrorCode.getErrorMessage(0)
        @Assert("UNKNOWN", e)
    }

    @TestCase
    public func test04(): Unit {
        let e = SnappyErrorCode.getErrorCode(0)
        let error = SnappyError(e)
        @Assert("[UNKNOWN] ", error.getMessage())
    }

    @TestCase
    public func test05(): Unit {
        let e = SnappyErrorCode.getErrorCode(0)
        let error = SnappyError(e, Exception("mess"))
        @Assert("[UNKNOWN] mess", error.getMessage())
    }

    @TestCase
    public func test06(): Unit {
        let e = SnappyErrorCode.getErrorCode(0)
        let error = SnappyError(e, Exception("mess"))
        @Assert("SnappyError: mess", error.toString())
    }

    @TestCase
    public func test07(): Unit {
        let e = SnappyErrorCode.getErrorCode(0)
        let error = SnappyIOException(e, "mess")
        @Assert("[UNKNOWN] mess", error.getMessage())
    }

    @TestCase
    public func test08(): Unit {
        let e = SnappyErrorCode.getErrorCode(0)
        let error = SnappyIOException(e, "mess")
        @Assert("SnappyIOException: mess", error.toString())
    }
}
