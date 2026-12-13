// The clipboard, and reading and writing its text.

package user

import { copyNonoverlapping } from "ptr"
import { HWND, HANDLE, BOOL, Error, toWide, fromWide } from "windows/foundation"
@cfg(target_os = "windows")
import { GlobalAlloc, GlobalLock, GlobalUnlock, GlobalSize, GlobalFree, GMEM_MOVEABLE } from "windows/system"
import { fromRawParts } from "slice"

public const CF_TEXT: uint32 = 1
public const CF_BITMAP: uint32 = 2
public const CF_UNICODETEXT: uint32 = 13
public const CF_HDROP: uint32 = 15

@cfg(target_os = "windows")
@link(name = "user32", kind = "dylib")
unsafe extern "C" {
    public func OpenClipboard(owner: HWND) -> BOOL
    public func CloseClipboard() -> BOOL
    public func EmptyClipboard() -> BOOL
    public func GetClipboardData(clipFormat: uint32) -> HANDLE
    public func SetClipboardData(clipFormat: uint32, mem: HANDLE) -> HANDLE
    public func IsClipboardFormatAvailable(clipFormat: uint32) -> BOOL
    public func GetClipboardSequenceNumber() -> uint32
    public func AddClipboardFormatListener(hwnd: HWND) -> BOOL
    public func RemoveClipboardFormatListener(hwnd: HWND) -> BOOL
}

/// The clipboard's text, or `None` if it holds none. `owner` may be 0.
/// Fails if another program has the clipboard open.
@cfg(target_os = "windows")
public func readClipboardText(owner: HWND) -> Result<Option<string>, Error> {
    if unsafe { OpenClipboard(owner) } == 0 {
        return Err(Error.lastError())
    }
    let h = unsafe { GetClipboardData(CF_UNICODETEXT) }
    var text: Option<string> = None
    if h != 0 {
        let p = unsafe { GlobalLock(h) } as *const uint16
        if !p.isNull() {
            let units = unsafe { GlobalSize(h) } / 2
            text = Some(fromWide(unsafe { fromRawParts(p, units) }))
            unsafe { GlobalUnlock(h) }
        }
    }
    unsafe { CloseClipboard() }
    Ok(text)
}

/// Replaces the clipboard's contents with `text`. `owner` may be 0.
/// Fails if another program has the clipboard open.
@cfg(target_os = "windows")
public func writeClipboardText(owner: HWND, text: &string) -> Result<(), Error> {
    let wide = toWide(text)
    let h = unsafe { GlobalAlloc(GMEM_MOVEABLE, wide.len() * 2) }
    if h == 0 {
        return Err(Error.lastError())
    }
    let p = unsafe { GlobalLock(h) } as *mut uint16
    unsafe { copyNonoverlapping(wide.asPtr(), p, wide.len()) }
    unsafe { GlobalUnlock(h) }
    if unsafe { OpenClipboard(owner) } == 0 {
        let err = Error.lastError()
        unsafe { GlobalFree(h) }
        return Err(err)
    }
    unsafe { EmptyClipboard() }
    // On success the clipboard owns `h`.
    let set = unsafe { SetClipboardData(CF_UNICODETEXT, h) }
    let err = Error.lastError()
    unsafe { CloseClipboard() }
    if set == 0 {
        unsafe { GlobalFree(h) }
        return Err(err)
    }
    Ok(())
}
