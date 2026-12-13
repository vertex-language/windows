// The registry, the desktop window manager, and GDI.

package windows_tests

@cfg(target_os = "windows")
import { ERROR_FILE_NOT_FOUND } from "windows/foundation"
@cfg(target_os = "windows")
import { HKEY_LOCAL_MACHINE, HKEY_CURRENT_USER, readString, readDword, appsUseDarkTheme } from "windows/registry"
@cfg(target_os = "windows")
import { GetStockObject, BLACK_BRUSH } from "windows/gdi"

@cfg(target_os = "windows")
@test
func registryValuesRead() {
    let key = "SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion"
    let product = readString(HKEY_LOCAL_MACHINE, key, "ProductName").unwrap()
    assert(product.startsWith("Windows"))
    let major = readDword(HKEY_LOCAL_MACHINE, key, "CurrentMajorVersionNumber").unwrap()
    assertEq(major, 10)
    let missing = readDword(HKEY_CURRENT_USER, "Software\\VertexNoSuchKey", "Nothing").unwrapErr()
    assertEq(missing.win32(), Some(ERROR_FILE_NOT_FOUND))
    // Either theme; reading it must not fail loudly.
    let _ = appsUseDarkTheme()
}

@cfg(target_os = "windows")
@test
func stockObjectsExist() {
    assert(unsafe { GetStockObject(BLACK_BRUSH) } != 0)
}
