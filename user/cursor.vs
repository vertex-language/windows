// Cursors and icons.

package user

import { HINSTANCE, HCURSOR, HICON, BOOL, makeIntResource } from "windows/foundation"

// System cursors, for `LoadCursorW(0, makeIntResource(id))`.
public const IDC_ARROW: uint16 = 32512
public const IDC_IBEAM: uint16 = 32513
public const IDC_WAIT: uint16 = 32514
public const IDC_CROSS: uint16 = 32515
public const IDC_UPARROW: uint16 = 32516
public const IDC_SIZENWSE: uint16 = 32642
public const IDC_SIZENESW: uint16 = 32643
public const IDC_SIZEWE: uint16 = 32644
public const IDC_SIZENS: uint16 = 32645
public const IDC_SIZEALL: uint16 = 32646
public const IDC_NO: uint16 = 32648
public const IDC_HAND: uint16 = 32649
public const IDC_APPSTARTING: uint16 = 32650
public const IDC_HELP: uint16 = 32651

// System icons, for `LoadIconW(0, makeIntResource(id))`.
public const IDI_APPLICATION: uint16 = 32512
public const IDI_ERROR: uint16 = 32513
public const IDI_QUESTION: uint16 = 32514
public const IDI_WARNING: uint16 = 32515
public const IDI_INFORMATION: uint16 = 32516

@cfg(target_os = "windows")
@link(name = "user32", kind = "dylib")
unsafe extern "C" {
    public func LoadCursorW(instance: HINSTANCE, name: *const uint16) -> HCURSOR
    public func LoadIconW(instance: HINSTANCE, name: *const uint16) -> HICON
    public func SetCursor(cursor: HCURSOR) -> HCURSOR
    public func GetCursor() -> HCURSOR
    public func ShowCursor(show: BOOL) -> int32
}

/// The system cursor `id` (`IDC_ARROW`, `IDC_IBEAM`, ...); 0 if there is none.
@cfg(target_os = "windows")
public func systemCursor(id: uint16) -> HCURSOR {
    unsafe { LoadCursorW(0, makeIntResource(id)) }
}
