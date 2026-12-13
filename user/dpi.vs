// DPI awareness and scale. A per-monitor-aware (v2) window gets
// `WM_DPICHANGED` when it moves between monitors of different scale; 96 DPI
// is 100%.

package user

import { HWND, HMONITOR, HRESULT, BOOL, RECT } from "windows/foundation"

/// A `DPI_AWARENESS_CONTEXT`: one of the constants below.
public type DPI_AWARENESS_CONTEXT = int

public const DPI_AWARENESS_CONTEXT_UNAWARE: DPI_AWARENESS_CONTEXT = -1
public const DPI_AWARENESS_CONTEXT_SYSTEM_AWARE: DPI_AWARENESS_CONTEXT = -2
public const DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE: DPI_AWARENESS_CONTEXT = -3
public const DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2: DPI_AWARENESS_CONTEXT = -4
public const DPI_AWARENESS_CONTEXT_UNAWARE_GDISCALED: DPI_AWARENESS_CONTEXT = -5

/// The DPI of 100% scale.
public const USER_DEFAULT_SCREEN_DPI: uint32 = 96

// `GetDpiForMonitor`'s kinds of DPI.
public const MDT_EFFECTIVE_DPI: int32 = 0
public const MDT_ANGULAR_DPI: int32 = 1
public const MDT_RAW_DPI: int32 = 2

@cfg(target_os = "windows")
@link(name = "user32", kind = "dylib")
unsafe extern "C" {
    public func SetProcessDpiAwarenessContext(context: DPI_AWARENESS_CONTEXT) -> BOOL
    public func GetDpiForWindow(hwnd: HWND) -> uint32
    public func GetDpiForSystem() -> uint32
    public func AdjustWindowRectExForDpi(rect: *mut RECT, style: uint32, menu: BOOL, exStyle: uint32, dpi: uint32) -> BOOL
    public func GetSystemMetricsForDpi(index: int32, dpi: uint32) -> int32
}

@cfg(target_os = "windows")
@link(name = "shcore", kind = "dylib")
unsafe extern "C" {
    public func GetDpiForMonitor(monitor: HMONITOR, dpiType: int32, dpiX: *mut uint32, dpiY: *mut uint32) -> HRESULT
}

/// `monitor`'s effective DPI (`GetDpiForMonitor`), or 96 if it can't be read.
@cfg(target_os = "windows")
public func monitorDpi(monitor: HMONITOR) -> uint32 {
    var x: uint32 = 0
    var y: uint32 = 0
    let hr = unsafe { GetDpiForMonitor(monitor, MDT_EFFECTIVE_DPI, &mut x as *mut uint32, &mut y as *mut uint32) }
    if hr < 0 || x == 0 { USER_DEFAULT_SCREEN_DPI } else { x }
}

/// `dpi` as a scale factor: 1.0 at 96 DPI, 1.5 at 144.
public func scaleFactor(dpi: uint32) -> float64 {
    dpi as float64 / USER_DEFAULT_SCREEN_DPI as float64
}
