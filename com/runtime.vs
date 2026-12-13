// Apartments, `CoCreateInstance`, and task-allocated memory.

package com

import { Drop } from "ops"
import { nullMut } from "ptr"
import { GUID, HRESULT, Error, check, fromWidePtr } from "windows/foundation"

public const COINIT_MULTITHREADED: uint32 = 0x0
public const COINIT_APARTMENTTHREADED: uint32 = 0x2
public const COINIT_DISABLE_OLE1DDE: uint32 = 0x4
public const COINIT_SPEED_OVER_MEMORY: uint32 = 0x8

public const CLSCTX_INPROC_SERVER: uint32 = 0x1
public const CLSCTX_INPROC_HANDLER: uint32 = 0x2
public const CLSCTX_LOCAL_SERVER: uint32 = 0x4
public const CLSCTX_ALL: uint32 = 0x17

/// `CoInitializeEx` was called on this thread with another apartment model.
public const RPC_E_CHANGED_MODE: HRESULT = -0x7FFE_FEFA   // 0x80010106
/// The class isn't registered.
public const REGDB_E_CLASSNOTREG: HRESULT = -0x7FFB_FEAC  // 0x80040154
/// The class is registered but can't be made, as on Server Core.
public const CLASS_E_CLASSNOTAVAILABLE: HRESULT = -0x7FFB_FEEF  // 0x80040111

@cfg(target_os = "windows")
@link(name = "ole32", kind = "dylib")
unsafe extern "C" {
    public func CoInitializeEx(reserved: *mut c_void, coinit: uint32) -> HRESULT
    public func CoUninitialize()
    public func CoCreateInstance(clsid: *const GUID, outer: *mut c_void, context: uint32, iid: *const GUID, out: *mut *mut c_void) -> HRESULT
    public func CoTaskMemAlloc(size: uint) -> *mut c_void
    public func CoTaskMemFree(p: *mut c_void)
}

/// COM initialized on this thread; uninitialized when dropped. Not `Send`:
/// it belongs to the thread that made it.
public struct Apartment {
    _notSend: *mut c_void
}

implement Apartment {
    /// Joins a single-threaded apartment, as UI threads must
    /// (`COINIT_APARTMENTTHREADED | COINIT_DISABLE_OLE1DDE`).
    @cfg(target_os = "windows")
    public func singleThreaded() -> Result<Apartment, Error> {
        Apartment.initialize(COINIT_APARTMENTTHREADED | COINIT_DISABLE_OLE1DDE)
    }

    /// Joins the process's multithreaded apartment.
    @cfg(target_os = "windows")
    public func multiThreaded() -> Result<Apartment, Error> {
        Apartment.initialize(COINIT_MULTITHREADED)
    }

    /// `CoInitializeEx(coinit)`. Already being in that apartment
    /// (`S_FALSE`) still succeeds, and still needs the matching uninitialize.
    @cfg(target_os = "windows")
    public func initialize(coinit: uint32) -> Result<Apartment, Error> {
        let hr = unsafe { CoInitializeEx(nullMut<c_void>(), coinit) }
        check(hr)?
        Ok(Apartment { _notSend: nullMut<c_void>() })
    }
}

implement Drop for Apartment {
    @cfg(target_os = "windows")
    func drop(&mut self) {
        unsafe { CoUninitialize() }
    }

    @cfg(not(target_os = "windows"))
    func drop(&mut self) {}
}

/// Reads and frees a string COM allocated with `CoTaskMemAlloc`, as
/// `IShellItem::GetDisplayName` returns.
@cfg(target_os = "windows")
public unsafe func takeTaskString(p: *mut uint16) -> string {
    if p.isNull() {
        return String.new()
    }
    let s = unsafe { fromWidePtr(p as *const uint16) }
    unsafe { CoTaskMemFree(p as *mut c_void) }
    s
}
