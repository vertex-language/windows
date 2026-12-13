// User: a window class and a message-only window driven through its
// message queue, window text, monitors, DPI, cursors and the clipboard.

package windows_tests

@cfg(target_os = "windows")
import {
    HWND, WPARAM, LPARAM, LRESULT, TRUE, toWide,
} from "windows/foundation"
@cfg(target_os = "windows")
import { currentModule, WAIT_TIMEOUT } from "windows/system"
@cfg(target_os = "windows")
import {
    WNDCLASSEXW, CREATESTRUCTW, MSG, RegisterClassExW, UnregisterClassW, DefWindowProcW,
    CreateWindowExW, DestroyWindow, IsWindow, GetWindowLongPtrW, SetWindowLongPtrW, PostMessageW,
    PeekMessageW, DispatchMessageW, MsgWaitForMultipleObjectsEx, GetDpiForSystem, GetSystemMetrics,
    HWND_MESSAGE, GWLP_USERDATA, WM_NCCREATE, WM_APP, PM_REMOVE, QS_ALLINPUT, MWMO_INPUTAVAILABLE,
    SM_CMONITORS, IDC_ARROW, IDC_IBEAM, USER_DEFAULT_SCREEN_DPI, setWindowText, windowText,
    monitors, monitorInfo, monitorDpi, currentDisplayMode, systemCursor, readClipboardText,
    writeClipboardText,
} from "windows/user"
@cfg(target_os = "windows")
import { nullMut, null } from "ptr"

/// What the test window's procedure counts, reached through
/// `GWLP_USERDATA`.
@cfg(target_os = "windows")
struct Received {
    count: uint32
    sum: uint
}

@cfg(target_os = "windows")
extern "C" func testWndProc(hwnd: HWND, msg: uint32, wParam: WPARAM, lParam: LPARAM) -> LRESULT {
    if msg == WM_NCCREATE {
        let create = unsafe { &*(lParam as *const CREATESTRUCTW) }
        unsafe { SetWindowLongPtrW(hwnd, GWLP_USERDATA, create.lpCreateParams as int) }
    } else if msg == WM_APP + 1 {
        let received = unsafe { &mut *(GetWindowLongPtrW(hwnd, GWLP_USERDATA) as *mut Received) }
        received.count += 1
        received.sum += wParam
        return 7
    }
    unsafe { DefWindowProcW(hwnd, msg, wParam, lParam) }
}

@cfg(target_os = "windows")
@test
func messageOnlyWindowReceivesPostedMessages() {
    let instance = currentModule()
    let name = toWide("VertexWindowsTest")
    let wc = WNDCLASSEXW.new(testWndProc, instance, name.asPtr())
    assert(unsafe { RegisterClassExW(&wc as *const WNDCLASSEXW) } != 0)

    var received = Received { count: 0, sum: 0 }
    let title = toWide("first")
    let hwnd = unsafe {
        CreateWindowExW(0, name.asPtr(), title.asPtr(), 0, 0, 0, 0, 0, HWND_MESSAGE, 0, instance, &mut received as *mut Received as *mut c_void)
    }
    assert(hwnd != 0)
    assertEq(windowText(hwnd), "first")
    setWindowText(hwnd, "second ✓").unwrap()
    assertEq(windowText(hwnd), "second ✓")

    // Nothing queued: the wait times out.
    assertEq(unsafe { MsgWaitForMultipleObjectsEx(0, null<int>(), 10, QS_ALLINPUT, MWMO_INPUTAVAILABLE) }, WAIT_TIMEOUT)

    for i in 1..4 {
        assert(unsafe { PostMessageW(hwnd, WM_APP + 1, i as WPARAM, 0) } != 0)
    }
    assertEq(unsafe { MsgWaitForMultipleObjectsEx(0, null<int>(), 1000, QS_ALLINPUT, MWMO_INPUTAVAILABLE) }, 0)
    var msg = MSG.default()
    while unsafe { PeekMessageW(&mut msg as *mut MSG, 0, 0, 0, PM_REMOVE) } != 0 {
        unsafe { DispatchMessageW(&msg as *const MSG) }
    }
    assertEq(received.count, 3)
    assertEq(received.sum, 6)

    assert(unsafe { DestroyWindow(hwnd) } != 0)
    assertEq(unsafe { IsWindow(hwnd) }, 0)
    assert(unsafe { UnregisterClassW(name.asPtr(), instance) } != 0)
}

@cfg(target_os = "windows")
@test
func monitorsDpiAndCursors() {
    assert(unsafe { GetDpiForSystem() } >= USER_DEFAULT_SCREEN_DPI)
    let list = monitors()
    assertEq(list.len() as int32, unsafe { GetSystemMetrics(SM_CMONITORS) })
    var primaries = 0
    for m in &list {
        let info = monitorInfo(*m).unwrap()
        assert(info.rcMonitor.width() > 0)
        assert(!info.deviceName().isEmpty())
        if info.isPrimary() {
            primaries += 1
        }
        assert(monitorDpi(*m) >= USER_DEFAULT_SCREEN_DPI)
        // A real display has a mode; a non-interactive session's placeholder
        // monitor (`WinDisc`) has none.
        if let Some(mode) = currentDisplayMode(&info.szDevice) {
            assertEq(mode.dmPelsWidth as int32, info.rcMonitor.width())
        }
    }
    if !list.isEmpty() {
        assertEq(primaries, 1)
    }
    assert(systemCursor(IDC_ARROW) != 0)
    assert(systemCursor(IDC_ARROW) != systemCursor(IDC_IBEAM))
}

@cfg(target_os = "windows")
@test
func clipboardTextRoundTrips() {
    writeClipboardText(0, "vertex ⇄ clipboard").unwrap()
    assertEq(readClipboardText(0).unwrap(), Some(String.from("vertex ⇄ clipboard")))
}
