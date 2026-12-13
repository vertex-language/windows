# windows

Win32 bindings for [Vertex](https://github.com/vertex-language/vertex), one package per API area, modeled after Rust's `windows-sys` and `windows` crates.

- **Microsoft's names.** Functions, structs, fields and constants keep their Win32 names (`CreateWindowExW`, `WNDCLASSEXW.lpfnWndProc`, `WM_DPICHANGED`), so Microsoft's documentation applies as written.
- **A thin safe layer on top.** camelCase helpers cover what's awkward raw: UTF-16 strings, errors, COM references, the clipboard, the registry, file dialogs.
- **No import libraries.** Each extern block names its DLL (`@link(name = "user32", kind = "dylib")`). Vertex's linker reads the DLL's exports directly, so there's no SDK to install.
- **Builds everywhere.** Types and constants exist on every target, so cross-platform code can name them. Anything that calls a DLL is `@cfg(target_os = "windows")`.

## Installation

Install Vertex, if you haven't yet:

```powershell
irm https://vertex-language.github.io/install.ps1 | iex
```

Then add `windows` to your module:

```bash
vertex add windows --git https://github.com/vertex-language/windows
```

## Packages

| Import | DLLs | Contents |
| --- | --- | --- |
| `"windows/foundation"` | kernel32 | `HWND` and other handles, `BOOL`, `WPARAM`/`LPARAM`, `POINT`, `RECT`, `GUID`, `HRESULT`, `Error`, `toWide`/`fromWide` |
| `"windows/system"` | kernel32 | `currentModule`, `loadLibrary`, events and waits, global memory |
| `"windows/com"` | ole32 | `Apartment`, `ComPtr<T>`, `Interface`, `IUnknown`, `vtableSlot` |
| `"windows/registry"` | advapi32 | `readDword`, `readString`, `appsUseDarkTheme` |
| `"windows/user"` | user32, shcore | window classes and windows, messages, input and raw input, cursors, monitors, DPI, clipboard, message boxes, timers, metrics |
| `"windows/gdi"` | gdi32, user32 | `BeginPaint`/`EndPaint`, device contexts, brushes, `rgb` |
| `"windows/dwm"` | dwmapi | window attributes (`setDarkMode`, corners, backdrops), `DwmFlush` |
| `"windows/shell"` | shell32 | `IShellItem`, `IShellItemArray`, `IFileOpenDialog`, `IFileSaveDialog` |

Packages build on one another: everything on `foundation`; `user` on `system` (clipboard memory); `shell` on `com`.

## Example

A window with a message loop, in the user's light or dark theme ([`examples/window`](examples/window/main.vs)):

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

## Layout

```
windows.vs            the root package: a map of the packages, nothing to import
<area>/               one directory per API area, named after Microsoft's, in lowercase
  <area>.vs           the package's overview, and anything its files share
  <topic>.vs          one file per topic (window.vs, message.vs, monitor.vs, ...): its
                      constants, structs, extern block, then the safe helpers
tests/                one package, windows_tests, with a file per area
```

### Adding to it

1. Find the API's area in Microsoft's documentation (`Win32::UI::WindowsAndMessaging` is `user`, `Win32::Graphics::Dwm` is `dwm`). Add to that package, or make a new one for a new area (`d3d12`, `dxgi`, `media`), with an overview in `<area>/<area>.vs` and a row in the table above.
2. Keep Microsoft's names, field order and types. Handles are `int`, and so are `DPI_AWARENESS_CONTEXT` and `HKEY`; a `W` string is `*const uint16`.
3. Mark structs `@repr(C)`, and add their x64 size to `structLayoutsMatchWin64` in `tests/foundation_tests.vs`.
4. Give each extern block the `@link` of the DLL that exports its functions, and `@cfg(target_os = "windows")`.
5. COM interfaces are marker types implementing `Interface`. Their methods are static functions taking `&ComPtr<T>`, which call `vtableSlot(this, n)`: name the slot numbers in constants. An interface with derived interfaces gets a trait for the shared methods, as `shell`'s `FileDialog` does.
6. Write safe helpers only where they save callers real work, in camelCase, returning `Result<_, Error>`.

## Testing

```bash
vertex test
```

On Windows this runs every test. Elsewhere it runs the portable ones (strings, errors, struct layouts). The file dialog test steps aside on systems with no dialogs, such as Server Core.
