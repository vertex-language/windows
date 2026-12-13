// The paint cycle: `WM_PAINT`'s `BeginPaint` and `EndPaint`, invalidating,
// and device contexts.

package gdi

import { HWND, HDC, HBRUSH, BOOL, RECT } from "windows/foundation"

public const RDW_INVALIDATE: uint32 = 0x0001
public const RDW_INTERNALPAINT: uint32 = 0x0002
public const RDW_ERASE: uint32 = 0x0004
public const RDW_ALLCHILDREN: uint32 = 0x0080
public const RDW_UPDATENOW: uint32 = 0x0100
public const RDW_FRAME: uint32 = 0x0400

@repr(C)
@derive(Clone, Copy)
public struct PAINTSTRUCT {
    public hdc: HDC
    public fErase: BOOL
    public rcPaint: RECT
    public fRestore: BOOL
    public fIncUpdate: BOOL
    public rgbReserved: [uint8; 32]
}

@cfg(target_os = "windows")
@link(name = "user32", kind = "dylib")
unsafe extern "C" {
    public func BeginPaint(hwnd: HWND, paint: *mut PAINTSTRUCT) -> HDC
    public func EndPaint(hwnd: HWND, paint: *const PAINTSTRUCT) -> BOOL
    public func InvalidateRect(hwnd: HWND, rect: *const RECT, erase: BOOL) -> BOOL
    public func ValidateRect(hwnd: HWND, rect: *const RECT) -> BOOL
    public func RedrawWindow(hwnd: HWND, update: *const RECT, region: int, flags: uint32) -> BOOL
    public func GetDC(hwnd: HWND) -> HDC
    public func ReleaseDC(hwnd: HWND, hdc: HDC) -> int32
    public func FillRect(hdc: HDC, rect: *const RECT, brush: HBRUSH) -> int32
}
