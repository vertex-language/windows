// Monitors: enumerating them, their bounds and work areas, and display modes.

package user

import { sizeOf, zeroed } from "mem"
import { HWND, HMONITOR, HDC, LPARAM, BOOL, TRUE, POINT, RECT, fromWide } from "windows/foundation"
import { null } from "ptr"

public const MONITOR_DEFAULTTONULL: uint32 = 0
public const MONITOR_DEFAULTTOPRIMARY: uint32 = 1
public const MONITOR_DEFAULTTONEAREST: uint32 = 2

public const MONITORINFOF_PRIMARY: uint32 = 1

/// `EnumDisplaySettingsW`'s mode number for the current mode.
public const ENUM_CURRENT_SETTINGS: uint32 = 0xFFFF_FFFF

/// Called once per monitor by `EnumDisplayMonitors`; return `TRUE` to go on.
public type MONITORENUMPROC = extern "C" func(HMONITOR, HDC, *mut RECT, LPARAM) -> BOOL

/// `MONITORINFOEXW`: a monitor's bounds, work area (without the taskbar),
/// flags, and device name (`\\.\DISPLAY1`).
@repr(C)
@derive(Clone, Copy)
public struct MONITORINFOEXW {
    public cbSize: uint32
    public rcMonitor: RECT
    public rcWork: RECT
    public dwFlags: uint32
    public szDevice: [uint16; 32]
}

implement MONITORINFOEXW {
    /// Zeroed, with `cbSize` set, for `GetMonitorInfoW`.
    public func new() -> MONITORINFOEXW {
        var info: MONITORINFOEXW = unsafe { zeroed() }
        info.cbSize = sizeOf<MONITORINFOEXW>() as uint32
        info
    }

    public func isPrimary(&self) -> bool { (self.dwFlags & MONITORINFOF_PRIMARY) != 0 }

    /// The device name, for `EnumDisplaySettingsW`.
    public func deviceName(&self) -> string { fromWide(&self.szDevice) }
}

/// `DEVMODEW`, with its union's display fields (not its printer fields).
@repr(C)
@derive(Clone, Copy)
public struct DEVMODEW {
    public dmDeviceName: [uint16; 32]
    public dmSpecVersion: uint16
    public dmDriverVersion: uint16
    public dmSize: uint16
    public dmDriverExtra: uint16
    public dmFields: uint32
    public dmPosition: POINT
    public dmDisplayOrientation: uint32
    public dmDisplayFixedOutput: uint32
    public dmColor: int16
    public dmDuplex: int16
    public dmYResolution: int16
    public dmTTOption: int16
    public dmCollate: int16
    public dmFormName: [uint16; 32]
    public dmLogPixels: uint16
    public dmBitsPerPel: uint32
    public dmPelsWidth: uint32
    public dmPelsHeight: uint32
    public dmDisplayFlags: uint32
    public dmDisplayFrequency: uint32
    public dmICMMethod: uint32
    public dmICMIntent: uint32
    public dmMediaType: uint32
    public dmDitherType: uint32
    public dmReserved1: uint32
    public dmReserved2: uint32
    public dmPanningWidth: uint32
    public dmPanningHeight: uint32
}

implement DEVMODEW {
    /// Zeroed, with `dmSize` set, for `EnumDisplaySettingsW`.
    public func new() -> DEVMODEW {
        var mode: DEVMODEW = unsafe { zeroed() }
        mode.dmSize = sizeOf<DEVMODEW>() as uint16
        mode
    }
}

@cfg(target_os = "windows")
@link(name = "user32", kind = "dylib")
unsafe extern "C" {
    public func EnumDisplayMonitors(hdc: HDC, clip: *const RECT, callback: MONITORENUMPROC, data: LPARAM) -> BOOL
    public func MonitorFromWindow(hwnd: HWND, flags: uint32) -> HMONITOR
    public func MonitorFromPoint(point: POINT, flags: uint32) -> HMONITOR
    public func GetMonitorInfoW(monitor: HMONITOR, info: *mut MONITORINFOEXW) -> BOOL
    public func EnumDisplaySettingsW(deviceName: *const uint16, modeNum: uint32, mode: *mut DEVMODEW) -> BOOL
}

@cfg(target_os = "windows")
extern "C" func collectMonitor(monitor: HMONITOR, _hdc: HDC, _rect: *mut RECT, data: LPARAM) -> BOOL {
    let list = unsafe { &mut *(data as *mut Vec<HMONITOR>) }
    list.push(monitor)
    TRUE
}

/// Every monitor attached to the desktop (`EnumDisplayMonitors`).
@cfg(target_os = "windows")
public func monitors() -> Vec<HMONITOR> {
    var list: Vec<HMONITOR> = Vec.new()
    unsafe { EnumDisplayMonitors(0, null<RECT>(), collectMonitor, &mut list as *mut Vec<HMONITOR> as LPARAM) }
    list
}

/// `monitor`'s bounds, work area and name (`GetMonitorInfoW`).
@cfg(target_os = "windows")
public func monitorInfo(monitor: HMONITOR) -> Option<MONITORINFOEXW> {
    var info = MONITORINFOEXW.new()
    if unsafe { GetMonitorInfoW(monitor, &mut info as *mut MONITORINFOEXW) } == 0 { None } else { Some(info) }
}

/// The current display mode of the monitor named `device`
/// (`MONITORINFOEXW.szDevice`), as `EnumDisplaySettingsW` reports it.
@cfg(target_os = "windows")
public func currentDisplayMode(device: &[uint16; 32]) -> Option<DEVMODEW> {
    var mode = DEVMODEW.new()
    if unsafe { EnumDisplaySettingsW(device.asPtr(), ENUM_CURRENT_SETTINGS, &mut mode as *mut DEVMODEW) } == 0 { None } else { Some(mode) }
}
