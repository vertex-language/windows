// `HRESULT`, Win32 error codes, and `Error`, which holds either as an
// `HRESULT` (a Win32 code `c` is `HRESULT_FROM_WIN32(c)`, `0x8007xxxx`).

package foundation

import { Debug, Display, Formatter, Result as FmtResult } from "fmt"
import { null } from "ptr"

/// A COM or Win32 status: negative is failure.
public type HRESULT = int32

public const S_OK: HRESULT = 0
public const S_FALSE: HRESULT = 1
public const E_NOTIMPL: HRESULT = -0x7FFF_BFFF       // 0x80004001
public const E_NOINTERFACE: HRESULT = -0x7FFF_BFFE   // 0x80004002
public const E_POINTER: HRESULT = -0x7FFF_BFFD       // 0x80004003
public const E_FAIL: HRESULT = -0x7FFF_BFFB          // 0x80004005
public const E_INVALIDARG: HRESULT = -0x7FF8_FFA9    // 0x80070057

public const ERROR_SUCCESS: uint32 = 0
public const ERROR_FILE_NOT_FOUND: uint32 = 2
public const ERROR_ACCESS_DENIED: uint32 = 5
public const ERROR_INVALID_HANDLE: uint32 = 6
public const ERROR_NOT_ENOUGH_MEMORY: uint32 = 8
public const ERROR_INVALID_PARAMETER: uint32 = 87
public const ERROR_INSUFFICIENT_BUFFER: uint32 = 122
public const ERROR_MORE_DATA: uint32 = 234
public const ERROR_CANCELLED: uint32 = 1223
public const ERROR_CLASS_ALREADY_EXISTS: uint32 = 1410

const FACILITY_WIN32: uint32 = 7
const FORMAT_MESSAGE_FROM_SYSTEM: uint32 = 0x1000
const FORMAT_MESSAGE_IGNORE_INSERTS: uint32 = 0x200

@cfg(target_os = "windows")
@link(name = "kernel32", kind = "dylib")
unsafe extern "C" {
    public func GetLastError() -> uint32
    public func SetLastError(code: uint32)
    public func FormatMessageW(flags: uint32, source: *const c_void, messageId: uint32, languageId: uint32, buffer: *mut uint16, size: uint32, args: *const c_void) -> uint32
}

/// True if `hr` is a success code (`SUCCEEDED`).
public func succeeded(hr: HRESULT) -> bool { hr >= 0 }

/// `Ok` for a success code, else the error (`hr` as `Error`).
public func check(hr: HRESULT) -> Result<(), Error> {
    if hr >= 0 { Ok(()) } else { Err(Error.fromHresult(hr)) }
}

/// A failed `HRESULT`, or a Win32 error code converted to one.
@derive(Clone, Copy, PartialEq, Eq)
public struct Error {
    code: HRESULT
}

implement Error {
    public func fromHresult(hr: HRESULT) -> Error { Error { code: hr } }

    /// The Win32 error `code` (`HRESULT_FROM_WIN32`).
    public func fromWin32(code: uint32) -> Error {
        if code == 0 || (code as int32) < 0 {
            return Error { code: code as int32 }
        }
        Error { code: (0x8000_0000 | (FACILITY_WIN32 << 16) | (code & 0xFFFF)) as int32 }
    }

    /// The calling thread's last Win32 error (`GetLastError`).
    @cfg(target_os = "windows")
    public func lastError() -> Error {
        Error.fromWin32(unsafe { GetLastError() })
    }

    public func hresult(&self) -> HRESULT { self.code }

    /// The Win32 error code, if this is one converted to an `HRESULT`.
    public func win32(&self) -> Option<uint32> {
        let v = self.code as uint32
        if (v & 0xFFFF_0000) == (0x8000_0000 | (FACILITY_WIN32 << 16)) {
            Some(v & 0xFFFF)
        } else {
            None
        }
    }

    /// The system's description of the error, without the trailing newline.
    @cfg(target_os = "windows")
    public func message(&self) -> string {
        let id = self.win32().unwrapOr(self.code as uint32)
        var buf: [uint16; 512] = [0; 512]
        let flags = FORMAT_MESSAGE_FROM_SYSTEM | FORMAT_MESSAGE_IGNORE_INSERTS
        let n = unsafe { FormatMessageW(flags, null<c_void>(), id, 0, buf.asMutPtr(), 512, null<c_void>()) }
        let text = fromWide(&buf[..n as uint])
        String.from(text.asStr().trimEnd())
    }

    @cfg(not(target_os = "windows"))
    public func message(&self) -> string { String.new() }
}

implement Debug for Error {
    func fmt(&self, f: &mut Formatter) -> FmtResult {
        write(f, "Error(0x{:08X})", self.code as uint32)
    }
}

implement Display for Error {
    func fmt(&self, f: &mut Formatter) -> FmtResult {
        let msg = self.message()
        if msg.isEmpty() {
            write(f, "HRESULT 0x{:08X}", self.code as uint32)
        } else {
            write(f, "{} (0x{:08X})", msg, self.code as uint32)
        }
    }
}
