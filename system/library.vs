// Modules: the running executable's handle, and loading DLLs at run time.

package system

import { HMODULE, HINSTANCE, BOOL, Error, toWide } from "windows/foundation"
import { null } from "ptr"

@cfg(target_os = "windows")
@link(name = "kernel32", kind = "dylib")
unsafe extern "C" {
    public func GetModuleHandleW(name: *const uint16) -> HMODULE
    public func LoadLibraryW(name: *const uint16) -> HMODULE
    public func GetProcAddress(module: HMODULE, name: *const uint8) -> *mut c_void
    public func FreeLibrary(module: HMODULE) -> BOOL
}

/// The handle of the running executable, which `RegisterClassExW` and
/// `CreateWindowExW` take as their `HINSTANCE`.
@cfg(target_os = "windows")
public func currentModule() -> HINSTANCE {
    unsafe { GetModuleHandleW(null<uint16>()) }
}

/// Loads the DLL `name` (`LoadLibraryW`).
@cfg(target_os = "windows")
public func loadLibrary(name: &string) -> Result<HMODULE, Error> {
    let wide = toWide(name)
    let h = unsafe { LoadLibraryW(wide.asPtr()) }
    if h == 0 { Err(Error.lastError()) } else { Ok(h) }
}

/// The address of `name` in `module`, or null (`GetProcAddress`).
@cfg(target_os = "windows")
public func procAddress(module: HMODULE, name: &string) -> *mut c_void {
    var bytes: Vec<uint8> = Vec.withCapacity(name.len() + 1)
    for b in name.bytes() {
        bytes.push(b)
    }
    bytes.push(0)
    unsafe { GetProcAddress(module, bytes.asPtr()) }
}
