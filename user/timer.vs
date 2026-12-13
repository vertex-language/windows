// Timers, which post `WM_TIMER` to a window.

package user

import { HWND, BOOL } from "windows/foundation"

/// The shortest timer interval, in milliseconds.
public const USER_TIMER_MINIMUM: uint32 = 0x0000_000A

@cfg(target_os = "windows")
@link(name = "user32", kind = "dylib")
unsafe extern "C" {
    public func SetTimer(hwnd: HWND, id: uint, milliseconds: uint32, timerProc: *const c_void) -> uint
    public func KillTimer(hwnd: HWND, id: uint) -> BOOL
}
