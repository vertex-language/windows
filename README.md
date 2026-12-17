# windows

Win32 bindings for [Vertex](https://github.com/vertex-language/vertex), organized by API area with direct DLL linking, native Win32 names, and thin safe helpers for UTF-16 strings, COM pointers, dialogs, and the registry.

## Installation

Install [Vertex](https://github.com/vertex-language/vertex) if you haven't yet:

```bash
# Linux and macOS
curl -fsSL https://vertex-language.github.io/install.sh | sh
```

```powershell
# Windows (PowerShell)
irm https://vertex-language.github.io/install.ps1 | iex
```

Then add `windows` to your module:

```bash
vertex add windows
```

## Usage

```vertex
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
```

Or add `windows` manually in `vs.mod`:

```pkl
deps {
    windows = "*"
}
```

For cross-platform modules, scope `windows` to Windows in `vs.mod`:

```pkl
target {
    windows {
        deps { windows = "*" }
    }
}
```

## Packages

| Import | DLLs | Contents |
| --- | --- | --- |
| `windows/foundation` | kernel32 | `HWND` and other handles, `BOOL`, `WPARAM`/`LPARAM`, `POINT`, `RECT`, `GUID`, `HRESULT`, `Error`, `toWide`/`fromWide` |
| `windows/system` | kernel32 | `currentModule`, `loadLibrary`, events and waits, global memory |
| `windows/com` | ole32 | `Apartment`, `ComPtr<T>`, `Interface`, `IUnknown`, `vtableSlot` |
| `windows/registry` | advapi32 | `readDword`, `readString`, `appsUseDarkTheme` |
| `windows/user` | user32, shcore | window classes and windows, messages, input and raw input, cursors, monitors, DPI, clipboard, message boxes, timers, metrics |
| `windows/gdi` | gdi32, user32 | `BeginPaint`/`EndPaint`, device contexts, brushes, `rgb` |
| `windows/dwm` | dwmapi | window attributes (`setDarkMode`, corners, backdrops), `DwmFlush` |
| `windows/shell` | shell32 | `IShellItem`, `IShellItemArray`, `IFileOpenDialog`, `IFileSaveDialog` |

## Examples

```bash
vertex run ./examples/window
```

## Testing

```bash
vertex test
```
