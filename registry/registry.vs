// The registry (`windows/registry`, advapi32): reading values, such as the
// user's light or dark app theme.

package registry

import { HKEY, Error, ERROR_SUCCESS, ERROR_MORE_DATA, toWide, fromWide } from "windows/foundation"
import { nullMut } from "ptr"

// Root keys. `HKEY`s are pointer-sized and these are sign-extended
// 32-bit values (`(HKEY)(LONG)0x80000001`).
public const HKEY_CLASSES_ROOT: HKEY = -0x8000_0000
public const HKEY_CURRENT_USER: HKEY = -0x7FFF_FFFF
public const HKEY_LOCAL_MACHINE: HKEY = -0x7FFF_FFFE
public const HKEY_USERS: HKEY = -0x7FFF_FFFD

// `RegGetValueW` type restrictions.
public const RRF_RT_REG_SZ: uint32 = 0x0000_0002
public const RRF_RT_REG_EXPAND_SZ: uint32 = 0x0000_0004
public const RRF_RT_REG_BINARY: uint32 = 0x0000_0008
public const RRF_RT_REG_DWORD: uint32 = 0x0000_0010
public const RRF_RT_REG_MULTI_SZ: uint32 = 0x0000_0020
public const RRF_RT_REG_QWORD: uint32 = 0x0000_0040
public const RRF_RT_ANY: uint32 = 0x0000_FFFF

// Value types.
public const REG_SZ: uint32 = 1
public const REG_EXPAND_SZ: uint32 = 2
public const REG_BINARY: uint32 = 3
public const REG_DWORD: uint32 = 4
public const REG_MULTI_SZ: uint32 = 7
public const REG_QWORD: uint32 = 11

@cfg(target_os = "windows")
@link(name = "advapi32", kind = "dylib")
unsafe extern "C" {
    public func RegGetValueW(key: HKEY, subKey: *const uint16, value: *const uint16, flags: uint32, valueType: *mut uint32, data: *mut c_void, dataSize: *mut uint32) -> int32
}

/// The `REG_DWORD` named `value` under `root\subKey`.
@cfg(target_os = "windows")
public func readDword(root: HKEY, subKey: &string, value: &string) -> Result<uint32, Error> {
    let k = toWide(subKey)
    let v = toWide(value)
    var data: uint32 = 0
    var size: uint32 = 4
    let status = unsafe { RegGetValueW(root, k.asPtr(), v.asPtr(), RRF_RT_REG_DWORD, nullMut<uint32>(), &mut data as *mut uint32 as *mut c_void, &mut size as *mut uint32) }
    if status as uint32 != ERROR_SUCCESS {
        return Err(Error.fromWin32(status as uint32))
    }
    Ok(data)
}

/// The `REG_SZ` (or `REG_EXPAND_SZ`, expanded) named `value` under `root\subKey`.
@cfg(target_os = "windows")
public func readString(root: HKEY, subKey: &string, value: &string) -> Result<string, Error> {
    let k = toWide(subKey)
    let v = toWide(value)
    let flags = RRF_RT_REG_SZ | RRF_RT_REG_EXPAND_SZ
    var buf: Vec<uint16> = Vec.new()
    var size: uint32 = 256
    loop {
        buf.resize((size as uint + 1) / 2, 0)
        let status = unsafe { RegGetValueW(root, k.asPtr(), v.asPtr(), flags, nullMut<uint32>(), buf.asMutPtr() as *mut c_void, &mut size as *mut uint32) }
        if status as uint32 == ERROR_SUCCESS {
            return Ok(fromWide(&buf[..(size as uint / 2)]))
        }
        if status as uint32 != ERROR_MORE_DATA {
            return Err(Error.fromWin32(status as uint32))
        }
    }
}

/// True when the user picked the dark app theme (Settings, Personalization,
/// Colors): `AppsUseLightTheme` is 0.
@cfg(target_os = "windows")
public func appsUseDarkTheme() -> bool {
    let key = "Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize"
    match readDword(HKEY_CURRENT_USER, key, "AppsUseLightTheme") {
        Ok(v) => v == 0
        Err(_) => false
    }
}
