// The desktop window manager (`windows/dwm`, dwmapi): window attributes
// such as the dark title bar, rounded corners and backdrops, and frame
// timing.

package dwm

import { HWND, HRESULT, BOOL, Error, check, toBool } from "windows/foundation"
import { sizeOf } from "mem"

// `DWMWINDOWATTRIBUTE`
public const DWMWA_NCRENDERING_ENABLED: uint32 = 1
public const DWMWA_TRANSITIONS_FORCEDISABLED: uint32 = 3
public const DWMWA_EXTENDED_FRAME_BOUNDS: uint32 = 9
public const DWMWA_CLOAK: uint32 = 13
public const DWMWA_CLOAKED: uint32 = 14
/// Dark title bar and borders (Windows 10 20H1 and later).
public const DWMWA_USE_IMMERSIVE_DARK_MODE: uint32 = 20
public const DWMWA_WINDOW_CORNER_PREFERENCE: uint32 = 33
public const DWMWA_BORDER_COLOR: uint32 = 34
public const DWMWA_CAPTION_COLOR: uint32 = 35
public const DWMWA_TEXT_COLOR: uint32 = 36
public const DWMWA_SYSTEMBACKDROP_TYPE: uint32 = 38

// `DWM_WINDOW_CORNER_PREFERENCE`
public const DWMWCP_DEFAULT: uint32 = 0
public const DWMWCP_DONOTROUND: uint32 = 1
public const DWMWCP_ROUND: uint32 = 2
public const DWMWCP_ROUNDSMALL: uint32 = 3

// `DWM_SYSTEMBACKDROP_TYPE`
public const DWMSBT_AUTO: uint32 = 0
public const DWMSBT_NONE: uint32 = 1
public const DWMSBT_MAINWINDOW: uint32 = 2
public const DWMSBT_TRANSIENTWINDOW: uint32 = 3
public const DWMSBT_TABBEDWINDOW: uint32 = 4

@repr(C)
@derive(Clone, Copy, Debug, Default)
public struct MARGINS {
    public cxLeftWidth: int32
    public cxRightWidth: int32
    public cyTopHeight: int32
    public cyBottomHeight: int32
}

@cfg(target_os = "windows")
@link(name = "dwmapi", kind = "dylib")
unsafe extern "C" {
    public func DwmSetWindowAttribute(hwnd: HWND, attribute: uint32, value: *const c_void, size: uint32) -> HRESULT
    public func DwmGetWindowAttribute(hwnd: HWND, attribute: uint32, value: *mut c_void, size: uint32) -> HRESULT
    public func DwmExtendFrameIntoClientArea(hwnd: HWND, margins: *const MARGINS) -> HRESULT
    public func DwmFlush() -> HRESULT
}

/// Gives `hwnd` a dark (or light) title bar and border.
@cfg(target_os = "windows")
public func setDarkMode(hwnd: HWND, dark: bool) -> Result<(), Error> {
    let value: BOOL = toBool(dark)
    check(unsafe { DwmSetWindowAttribute(hwnd, DWMWA_USE_IMMERSIVE_DARK_MODE, &value as *const BOOL as *const c_void, sizeOf<BOOL>() as uint32) })
}

/// Sets a `uint32`-valued attribute, such as `DWMWA_WINDOW_CORNER_PREFERENCE`
/// or `DWMWA_SYSTEMBACKDROP_TYPE`.
@cfg(target_os = "windows")
public func setAttribute(hwnd: HWND, attribute: uint32, value: uint32) -> Result<(), Error> {
    check(unsafe { DwmSetWindowAttribute(hwnd, attribute, &value as *const uint32 as *const c_void, sizeOf<uint32>() as uint32) })
}
