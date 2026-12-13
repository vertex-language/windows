// A top-level window with a message loop, in the system's light or dark
// theme. Run it with `vertex run examples/window`.

package main

import { nullMut } from "ptr"
import { HWND, WPARAM, LPARAM, LRESULT, toWide } from "windows/foundation"
import { currentModule } from "windows/system"
import {
    WNDCLASSEXW, MSG, RegisterClassExW, CreateWindowExW, DefWindowProcW, ShowWindow, GetMessageW,
    TranslateMessage, DispatchMessageW, PostQuitMessage, WS_OVERLAPPEDWINDOW, CW_USEDEFAULT,
    SW_SHOW, WM_DESTROY, IDC_ARROW, systemCursor,
} from "windows/user"
import { setDarkMode } from "windows/dwm"
import { appsUseDarkTheme } from "windows/registry"

extern "C" func wndProc(hwnd: HWND, msg: uint32, wParam: WPARAM, lParam: LPARAM) -> LRESULT {
    if msg == WM_DESTROY {
        unsafe { PostQuitMessage(0) }
        return 0
    }
    unsafe { DefWindowProcW(hwnd, msg, wParam, lParam) }
}

func main() {
    let instance = currentModule()
    let className = toWide("VertexWindow")
    var wc = WNDCLASSEXW.new(wndProc, instance, className.asPtr())
    wc.hCursor = systemCursor(IDC_ARROW)
    unsafe { RegisterClassExW(&wc as *const WNDCLASSEXW) }

    let title = toWide("Hello from Vertex")
    let hwnd = unsafe {
        CreateWindowExW(0, className.asPtr(), title.asPtr(), WS_OVERLAPPEDWINDOW, CW_USEDEFAULT, CW_USEDEFAULT, 800, 600, 0, 0, instance, nullMut<c_void>())
    }
    let _ = setDarkMode(hwnd, appsUseDarkTheme())
    unsafe { ShowWindow(hwnd, SW_SHOW) }

    var msg = MSG.default()
    loop {
        let got = unsafe { GetMessageW(&mut msg as *mut MSG, 0, 0, 0) }
        if got <= 0 {
            break
        }
        unsafe { TranslateMessage(&msg as *const MSG) }
        unsafe { DispatchMessageW(&msg as *const MSG) }
    }
}
