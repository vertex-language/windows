// Window classes and the window procedure.

package user

import { sizeOf } from "mem"
import { HWND, HINSTANCE, HICON, HCURSOR, HBRUSH, WPARAM, LPARAM, LRESULT, ATOM, BOOL } from "windows/foundation"
import { null } from "ptr"

/// A window procedure: receives every message sent or dispatched to the
/// class's windows, and passes the ones it doesn't handle to `DefWindowProcW`.
public type WNDPROC = extern "C" func(HWND, uint32, WPARAM, LPARAM) -> LRESULT

public const CS_VREDRAW: uint32 = 0x0001
public const CS_HREDRAW: uint32 = 0x0002
public const CS_DBLCLKS: uint32 = 0x0008
public const CS_OWNDC: uint32 = 0x0020
public const CS_NOCLOSE: uint32 = 0x0200

@repr(C)
public struct WNDCLASSEXW {
    public cbSize: uint32
    public style: uint32
    public lpfnWndProc: WNDPROC
    public cbClsExtra: int32
    public cbWndExtra: int32
    public hInstance: HINSTANCE
    public hIcon: HICON
    public hCursor: HCURSOR
    public hbrBackground: HBRUSH
    public lpszMenuName: *const uint16
    public lpszClassName: *const uint16
    public hIconSm: HICON
}

implement WNDCLASSEXW {
    /// A class named `className` (a nul-terminated UTF-16 string that must
    /// outlive the `RegisterClassExW` call) with window procedure `wndProc`,
    /// and every other field zero.
    public func new(wndProc: WNDPROC, instance: HINSTANCE, className: *const uint16) -> WNDCLASSEXW {
        WNDCLASSEXW {
            cbSize: sizeOf<WNDCLASSEXW>() as uint32,
            style: 0,
            lpfnWndProc: wndProc,
            cbClsExtra: 0,
            cbWndExtra: 0,
            hInstance: instance,
            hIcon: 0,
            hCursor: 0,
            hbrBackground: 0,
            lpszMenuName: null<uint16>(),
            lpszClassName: className,
            hIconSm: 0,
        }
    }
}

@cfg(target_os = "windows")
@link(name = "user32", kind = "dylib")
unsafe extern "C" {
    public func RegisterClassExW(wndClass: *const WNDCLASSEXW) -> ATOM
    public func UnregisterClassW(className: *const uint16, instance: HINSTANCE) -> BOOL
    public func DefWindowProcW(hwnd: HWND, msg: uint32, wParam: WPARAM, lParam: LPARAM) -> LRESULT
}
