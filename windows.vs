// Win32 bindings for Vertex, one package per API area.
//
// | Import                 | Area                                             |
// | ---------------------- | ------------------------------------------------ |
// | `"windows/foundation"` | handles, geometry, GUIDs, errors, UTF-16 strings |
// | `"windows/system"`     | modules, threads, events and waits, memory       |
// | `"windows/com"`        | COM: apartments, `ComPtr<T>`, `IUnknown`         |
// | `"windows/registry"`   | the registry                                     |
// | `"windows/user"`       | windows, messages, input, monitors, DPI, clipboard |
// | `"windows/gdi"`        | painting, brushes                                |
// | `"windows/dwm"`        | the desktop window manager                       |
// | `"windows/shell"`      | shell items, file dialogs                        |
//
// This root package is the map; import the area you need.

package windows
