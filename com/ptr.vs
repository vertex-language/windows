// `ComPtr<T>`: an owned reference to a COM object, released on `Drop`.

package com

import { Drop } from "ops"
import { Clone } from "clone"
import { PartialEq, Eq } from "cmp"
import { Debug, Formatter, Result as FmtResult } from "fmt"
import { PhantomData } from "marker"
import { transmute, forget } from "mem"
import { nullMut } from "ptr"
import { GUID, HRESULT, Error, E_POINTER, E_NOINTERFACE, check } from "windows/foundation"

/// An owned reference to a COM object through interface `T`. `Clone` calls
/// `AddRef`; `Drop` calls `Release`. Not `Send`: most COM objects belong to
/// the apartment that made them.
public struct ComPtr<T: Interface> {
    raw: *mut c_void
    _marker: PhantomData<*mut T>
}

implement<T: Interface> ComPtr<T> {
    /// Takes ownership of `raw`, a reference to `T` the caller owns (from an
    /// out-parameter, say). `None` if `raw` is null.
    public unsafe func fromRaw(raw: *mut c_void) -> Option<ComPtr<T>> {
        if raw.isNull() { None } else { Some(ComPtr { raw, _marker: PhantomData }) }
    }

    /// Creates an object of class `clsid` and returns its `T` interface
    /// (`CoCreateInstance`, in-process). The thread must be in an apartment.
    @cfg(target_os = "windows")
    public func create(clsid: &GUID) -> Result<ComPtr<T>, Error> {
        let iid = T.iid()
        var out = nullMut<c_void>()
        let hr = unsafe { CoCreateInstance(clsid as *const GUID, nullMut<c_void>(), CLSCTX_INPROC_SERVER, &iid as *const GUID, &mut out as *mut *mut c_void) }
        check(hr)?
        match unsafe { ComPtr.fromRaw(out) } {
            Some(p) => Ok(p)
            None => Err(Error.fromHresult(E_POINTER))
        }
    }

    /// The same object through interface `U` (`QueryInterface`).
    public func cast<U: Interface>(&self) -> Result<ComPtr<U>, Error> {
        let iid = U.iid()
        var out = nullMut<c_void>()
        let query: extern "C" func(*mut c_void, *const GUID, *mut *mut c_void) -> HRESULT = unsafe { transmute(vtableSlot(self.raw, 0)) }
        check(query(self.raw, &iid as *const GUID, &mut out as *mut *mut c_void))?
        match unsafe { ComPtr.fromRaw(out) } {
            Some(p) => Ok(p)
            None => Err(Error.fromHresult(E_NOINTERFACE))
        }
    }

    /// The interface pointer, still owned by this `ComPtr`.
    public func asRaw(&self) -> *mut c_void { self.raw }

    /// The interface pointer; the caller now owns the reference.
    public func intoRaw(self) -> *mut c_void {
        let raw = self.raw
        forget(self)
        raw
    }
}

implement<T: Interface> Clone for ComPtr<T> {
    func clone(&self) -> ComPtr<T> {
        let addRef: extern "C" func(*mut c_void) -> uint32 = unsafe { transmute(vtableSlot(self.raw, 1)) }
        addRef(self.raw)
        ComPtr { raw: self.raw, _marker: PhantomData }
    }
}

implement<T: Interface> Drop for ComPtr<T> {
    func drop(&mut self) {
        let release: extern "C" func(*mut c_void) -> uint32 = unsafe { transmute(vtableSlot(self.raw, 2)) }
        release(self.raw)
    }
}

implement<T: Interface> PartialEq for ComPtr<T> {
    func eq(&self, other: &ComPtr<T>) -> bool { self.raw == other.raw }
}

implement<T: Interface> Eq for ComPtr<T> {}

implement<T: Interface> Debug for ComPtr<T> {
    func fmt(&self, f: &mut Formatter) -> FmtResult {
        write(f, "ComPtr({:?})", self.raw)
    }
}
