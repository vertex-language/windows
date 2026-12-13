// System metrics and parameters: screen size, double-click and drag
// thresholds, wheel scroll lines.

package user

import { BOOL } from "windows/foundation"

public const SM_CXSCREEN: int32 = 0
public const SM_CYSCREEN: int32 = 1
public const SM_SWAPBUTTON: int32 = 23
public const SM_CXDOUBLECLK: int32 = 36
public const SM_CYDOUBLECLK: int32 = 37
public const SM_CXDRAG: int32 = 68
public const SM_CYDRAG: int32 = 69
public const SM_XVIRTUALSCREEN: int32 = 76
public const SM_YVIRTUALSCREEN: int32 = 77
public const SM_CXVIRTUALSCREEN: int32 = 78
public const SM_CYVIRTUALSCREEN: int32 = 79
public const SM_CMONITORS: int32 = 80

public const SPI_GETWHEELSCROLLLINES: uint32 = 0x0068
public const SPI_GETWHEELSCROLLCHARS: uint32 = 0x006C

@cfg(target_os = "windows")
@link(name = "user32", kind = "dylib")
unsafe extern "C" {
    public func GetSystemMetrics(index: int32) -> int32
    public func SystemParametersInfoW(action: uint32, param: uint32, data: *mut c_void, winIni: uint32) -> BOOL
    public func GetDoubleClickTime() -> uint32
    public func GetCaretBlinkTime() -> uint32
}
