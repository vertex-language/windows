// Brushes and stock objects.

package gdi

import { HDC, HBRUSH, HGDIOBJ, COLORREF, BOOL } from "windows/foundation"

public const WHITE_BRUSH: int32 = 0
public const LTGRAY_BRUSH: int32 = 1
public const GRAY_BRUSH: int32 = 2
public const DKGRAY_BRUSH: int32 = 3
public const BLACK_BRUSH: int32 = 4
public const NULL_BRUSH: int32 = 5

// System colors, for `GetSysColorBrush`.
public const COLOR_WINDOW: int32 = 5
public const COLOR_WINDOWTEXT: int32 = 8
public const COLOR_BTNFACE: int32 = 15

// `GetDeviceCaps` indexes.
public const LOGPIXELSX: int32 = 88
public const LOGPIXELSY: int32 = 90

@cfg(target_os = "windows")
@link(name = "gdi32", kind = "dylib")
unsafe extern "C" {
    public func GetStockObject(index: int32) -> HGDIOBJ
    public func CreateSolidBrush(color: COLORREF) -> HBRUSH
    public func DeleteObject(object: HGDIOBJ) -> BOOL
    public func GetDeviceCaps(hdc: HDC, index: int32) -> int32
}

@cfg(target_os = "windows")
@link(name = "user32", kind = "dylib")
unsafe extern "C" {
    public func GetSysColorBrush(index: int32) -> HBRUSH
}
