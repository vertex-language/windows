// Handles and message scalars. Handles are `int`, as in `std`: they are
// opaque, never dereferenced, and the special ones (`HWND_MESSAGE` is -3,
// `HKEY_CURRENT_USER` is 0x80000001 sign-extended) can then be constants.

package foundation

public type HANDLE = int
public type HWND = int
public type HINSTANCE = int
public type HMODULE = int
public type HMONITOR = int
public type HICON = int
public type HCURSOR = int
public type HBRUSH = int
public type HMENU = int
public type HDC = int
public type HGDIOBJ = int
public type HGLOBAL = int
public type HKEY = int

/// A window message's first parameter.
public type WPARAM = uint
/// A window message's second parameter.
public type LPARAM = int
/// A window procedure's result.
public type LRESULT = int
/// A registered class name.
public type ATOM = uint16
/// A color: `0x00BBGGRR`.
public type COLORREF = uint32

public const INVALID_HANDLE_VALUE: HANDLE = -1

/// The low 16 bits of `v` (`LOWORD`).
public func loword(v: uint) -> uint16 { (v & 0xFFFF) as uint16 }

/// Bits 16 to 31 of `v` (`HIWORD`).
public func hiword(v: uint) -> uint16 { ((v >> 16) & 0xFFFF) as uint16 }

/// The signed x coordinate packed in a message's `LPARAM` (`GET_X_LPARAM`).
public func xFromLparam(l: LPARAM) -> int32 { loword(l as uint) as int16 as int32 }

/// The signed y coordinate packed in a message's `LPARAM` (`GET_Y_LPARAM`).
public func yFromLparam(l: LPARAM) -> int32 { hiword(l as uint) as int16 as int32 }

/// A resource identifier passed where a string name is expected
/// (`MAKEINTRESOURCEW`), such as `IDC_ARROW` for `LoadCursorW`.
public func makeIntResource(id: uint16) -> *const uint16 { id as uint as *const uint16 }
