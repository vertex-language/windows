// Creating, placing, showing and styling windows.

package user

import { HWND, HINSTANCE, HMENU, BOOL, POINT, RECT, Error, toWide, fromWide } from "windows/foundation"

public const WS_OVERLAPPED: uint32 = 0x0000_0000
public const WS_POPUP: uint32 = 0x8000_0000
public const WS_CHILD: uint32 = 0x4000_0000
public const WS_MINIMIZE: uint32 = 0x2000_0000
public const WS_VISIBLE: uint32 = 0x1000_0000
public const WS_DISABLED: uint32 = 0x0800_0000
public const WS_CLIPSIBLINGS: uint32 = 0x0400_0000
public const WS_CLIPCHILDREN: uint32 = 0x0200_0000
public const WS_MAXIMIZE: uint32 = 0x0100_0000
public const WS_CAPTION: uint32 = 0x00C0_0000
public const WS_BORDER: uint32 = 0x0080_0000
public const WS_DLGFRAME: uint32 = 0x0040_0000
public const WS_VSCROLL: uint32 = 0x0020_0000
public const WS_HSCROLL: uint32 = 0x0010_0000
public const WS_SYSMENU: uint32 = 0x0008_0000
public const WS_THICKFRAME: uint32 = 0x0004_0000
public const WS_MINIMIZEBOX: uint32 = 0x0002_0000
public const WS_MAXIMIZEBOX: uint32 = 0x0001_0000
public const WS_OVERLAPPEDWINDOW: uint32 = 0x00CF_0000

public const WS_EX_DLGMODALFRAME: uint32 = 0x0000_0001
public const WS_EX_TOPMOST: uint32 = 0x0000_0008
public const WS_EX_ACCEPTFILES: uint32 = 0x0000_0010
public const WS_EX_TRANSPARENT: uint32 = 0x0000_0020
public const WS_EX_TOOLWINDOW: uint32 = 0x0000_0080
public const WS_EX_WINDOWEDGE: uint32 = 0x0000_0100
public const WS_EX_CLIENTEDGE: uint32 = 0x0000_0200
public const WS_EX_OVERLAPPEDWINDOW: uint32 = 0x0000_0300
public const WS_EX_APPWINDOW: uint32 = 0x0004_0000
public const WS_EX_LAYERED: uint32 = 0x0008_0000
public const WS_EX_NOREDIRECTIONBITMAP: uint32 = 0x0020_0000
public const WS_EX_NOACTIVATE: uint32 = 0x0800_0000

/// Lets the system choose a position or size (`CW_USEDEFAULT`).
public const CW_USEDEFAULT: int32 = -0x7FFF_FFFF - 1

/// The parent of a message-only window: never shown, never enumerated,
/// it only receives messages.
public const HWND_MESSAGE: HWND = -3
public const HWND_TOP: HWND = 0
public const HWND_BOTTOM: HWND = 1
public const HWND_TOPMOST: HWND = -1
public const HWND_NOTOPMOST: HWND = -2

public const SW_HIDE: int32 = 0
public const SW_SHOWNORMAL: int32 = 1
public const SW_SHOWMINIMIZED: int32 = 2
public const SW_SHOWMAXIMIZED: int32 = 3
public const SW_SHOWNOACTIVATE: int32 = 4
public const SW_SHOW: int32 = 5
public const SW_MINIMIZE: int32 = 6
public const SW_SHOWMINNOACTIVE: int32 = 7
public const SW_SHOWNA: int32 = 8
public const SW_RESTORE: int32 = 9
public const SW_SHOWDEFAULT: int32 = 10

public const SWP_NOSIZE: uint32 = 0x0001
public const SWP_NOMOVE: uint32 = 0x0002
public const SWP_NOZORDER: uint32 = 0x0004
public const SWP_NOREDRAW: uint32 = 0x0008
public const SWP_NOACTIVATE: uint32 = 0x0010
public const SWP_FRAMECHANGED: uint32 = 0x0020
public const SWP_SHOWWINDOW: uint32 = 0x0040
public const SWP_HIDEWINDOW: uint32 = 0x0080
public const SWP_NOOWNERZORDER: uint32 = 0x0200

public const GWLP_WNDPROC: int32 = -4
public const GWLP_HINSTANCE: int32 = -6
public const GWLP_ID: int32 = -12
public const GWL_STYLE: int32 = -16
public const GWL_EXSTYLE: int32 = -20
public const GWLP_USERDATA: int32 = -21

public const FLASHW_STOP: uint32 = 0
public const FLASHW_CAPTION: uint32 = 0x1
public const FLASHW_TRAY: uint32 = 0x2
public const FLASHW_ALL: uint32 = 0x3
public const FLASHW_TIMER: uint32 = 0x4
public const FLASHW_TIMERNOFG: uint32 = 0xC

/// What `WM_NCCREATE` and `WM_CREATE` point their `LPARAM` at:
/// `lpCreateParams` is `CreateWindowExW`'s last argument.
@repr(C)
public struct CREATESTRUCTW {
    public lpCreateParams: *mut c_void
    public hInstance: HINSTANCE
    public hMenu: HMENU
    public hwndParent: HWND
    public cy: int32
    public cx: int32
    public y: int32
    public x: int32
    public style: int32
    public lpszName: *const uint16
    public lpszClass: *const uint16
    public dwExStyle: uint32
}

/// What `WM_GETMINMAXINFO` points its `LPARAM` at.
@repr(C)
@derive(Clone, Copy, Debug, Default)
public struct MINMAXINFO {
    public ptReserved: POINT
    public ptMaxSize: POINT
    public ptMaxPosition: POINT
    public ptMinTrackSize: POINT
    public ptMaxTrackSize: POINT
}

/// What `WM_WINDOWPOSCHANGING` and `WM_WINDOWPOSCHANGED` point their
/// `LPARAM` at.
@repr(C)
@derive(Clone, Copy, Debug, Default)
public struct WINDOWPOS {
    public hwnd: HWND
    public hwndInsertAfter: HWND
    public x: int32
    public y: int32
    public cx: int32
    public cy: int32
    public flags: uint32
}

@repr(C)
@derive(Clone, Copy, Debug, Default)
public struct FLASHWINFO {
    public cbSize: uint32
    public hwnd: HWND
    public dwFlags: uint32
    public uCount: uint32
    public dwTimeout: uint32
}

@cfg(target_os = "windows")
@link(name = "user32", kind = "dylib")
unsafe extern "C" {
    public func CreateWindowExW(exStyle: uint32, className: *const uint16, windowName: *const uint16, style: uint32, x: int32, y: int32, width: int32, height: int32, parent: HWND, menu: HMENU, instance: HINSTANCE, param: *mut c_void) -> HWND
    public func DestroyWindow(hwnd: HWND) -> BOOL
    public func ShowWindow(hwnd: HWND, cmdShow: int32) -> BOOL
    public func UpdateWindow(hwnd: HWND) -> BOOL
    public func IsWindow(hwnd: HWND) -> BOOL
    public func IsWindowVisible(hwnd: HWND) -> BOOL
    public func IsIconic(hwnd: HWND) -> BOOL
    public func IsZoomed(hwnd: HWND) -> BOOL
    public func SetWindowTextW(hwnd: HWND, text: *const uint16) -> BOOL
    public func GetWindowTextW(hwnd: HWND, text: *mut uint16, maxCount: int32) -> int32
    public func GetWindowTextLengthW(hwnd: HWND) -> int32
    public func GetWindowRect(hwnd: HWND, rect: *mut RECT) -> BOOL
    public func GetClientRect(hwnd: HWND, rect: *mut RECT) -> BOOL
    public func SetWindowPos(hwnd: HWND, insertAfter: HWND, x: int32, y: int32, cx: int32, cy: int32, flags: uint32) -> BOOL
    public func GetWindowLongPtrW(hwnd: HWND, index: int32) -> int
    public func SetWindowLongPtrW(hwnd: HWND, index: int32, value: int) -> int
    public func ClientToScreen(hwnd: HWND, point: *mut POINT) -> BOOL
    public func ScreenToClient(hwnd: HWND, point: *mut POINT) -> BOOL
    public func AdjustWindowRectEx(rect: *mut RECT, style: uint32, menu: BOOL, exStyle: uint32) -> BOOL
    public func SetForegroundWindow(hwnd: HWND) -> BOOL
    public func GetForegroundWindow() -> HWND
    public func SetActiveWindow(hwnd: HWND) -> HWND
    public func SetFocus(hwnd: HWND) -> HWND
    public func GetFocus() -> HWND
    public func EnableWindow(hwnd: HWND, enable: BOOL) -> BOOL
    public func FlashWindowEx(info: *const FLASHWINFO) -> BOOL
}

/// Sets `hwnd`'s title (`SetWindowTextW`).
@cfg(target_os = "windows")
public func setWindowText(hwnd: HWND, text: &string) -> Result<(), Error> {
    let wide = toWide(text)
    if unsafe { SetWindowTextW(hwnd, wide.asPtr()) } == 0 { Err(Error.lastError()) } else { Ok(()) }
}

/// `hwnd`'s title (`GetWindowTextW`).
@cfg(target_os = "windows")
public func windowText(hwnd: HWND) -> string {
    let len = unsafe { GetWindowTextLengthW(hwnd) }
    if len <= 0 {
        return String.new()
    }
    var buf: Vec<uint16> = Vec.new()
    buf.resize(len as uint + 1, 0)
    let n = unsafe { GetWindowTextW(hwnd, buf.asMutPtr(), len + 1) }
    fromWide(&buf[..n as uint])
}

/// `hwnd`'s client area, in client coordinates (`GetClientRect`).
@cfg(target_os = "windows")
public func clientRect(hwnd: HWND) -> RECT {
    var r = RECT { left: 0, top: 0, right: 0, bottom: 0 }
    unsafe { GetClientRect(hwnd, &mut r as *mut RECT) }
    r
}

/// `hwnd`'s bounds, frame included, in screen coordinates (`GetWindowRect`).
@cfg(target_os = "windows")
public func windowRect(hwnd: HWND) -> RECT {
    var r = RECT { left: 0, top: 0, right: 0, bottom: 0 }
    unsafe { GetWindowRect(hwnd, &mut r as *mut RECT) }
    r
}
