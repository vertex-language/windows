// Message boxes.

package user

import { HWND, toWide } from "windows/foundation"

public const MB_OK: uint32 = 0x0000_0000
public const MB_OKCANCEL: uint32 = 0x0000_0001
public const MB_ABORTRETRYIGNORE: uint32 = 0x0000_0002
public const MB_YESNOCANCEL: uint32 = 0x0000_0003
public const MB_YESNO: uint32 = 0x0000_0004
public const MB_RETRYCANCEL: uint32 = 0x0000_0005
public const MB_ICONERROR: uint32 = 0x0000_0010
public const MB_ICONQUESTION: uint32 = 0x0000_0020
public const MB_ICONWARNING: uint32 = 0x0000_0030
public const MB_ICONINFORMATION: uint32 = 0x0000_0040
public const MB_DEFBUTTON2: uint32 = 0x0000_0100
public const MB_DEFBUTTON3: uint32 = 0x0000_0200
public const MB_APPLMODAL: uint32 = 0x0000_0000
public const MB_SYSTEMMODAL: uint32 = 0x0000_1000
public const MB_TASKMODAL: uint32 = 0x0000_2000
public const MB_SETFOREGROUND: uint32 = 0x0001_0000
public const MB_TOPMOST: uint32 = 0x0004_0000

// The button a message box was closed with.
public const IDOK: int32 = 1
public const IDCANCEL: int32 = 2
public const IDABORT: int32 = 3
public const IDRETRY: int32 = 4
public const IDIGNORE: int32 = 5
public const IDYES: int32 = 6
public const IDNO: int32 = 7

@cfg(target_os = "windows")
@link(name = "user32", kind = "dylib")
unsafe extern "C" {
    public func MessageBoxW(owner: HWND, text: *const uint16, caption: *const uint16, style: uint32) -> int32
}

/// Shows a modal message box and returns the button it was closed with
/// (`IDOK`, `IDYES`, ...), or 0 if it couldn't be shown.
@cfg(target_os = "windows")
public func messageBox(owner: HWND, text: &string, caption: &string, style: uint32) -> int32 {
    let t = toWide(text)
    let c = toWide(caption)
    unsafe { MessageBoxW(owner, t.asPtr(), c.asPtr(), style) }
}
