// `Interface`, `IUnknown`, and calling through a vtable.

package com

import { GUID } from "windows/foundation"

/// A COM interface: a marker type naming its IID.
public trait Interface {
    func iid() -> GUID
}

/// The interface every COM object implements: reference counting
/// (`AddRef`, `Release`) and `QueryInterface`, slots 0 to 2 of every vtable.
public struct IUnknown

public const IID_IUnknown: GUID = GUID {
    data1: 0x0000_0000, data2: 0x0000, data3: 0x0000,
    data4: [0xC0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x46],
}

implement Interface for IUnknown {
    func iid() -> GUID { IID_IUnknown }
}

/// Slot `index` of the vtable of the COM object at `this`: a method
/// pointer to `transmute` to its `extern "C" func(this, ...)` type.
/// Slots count from `IUnknown`'s three, through each base interface's
/// methods in declaration order.
public unsafe func vtableSlot(this: *mut c_void, index: uint) -> *const c_void {
    let vtable = unsafe { *(this as *const *const *const c_void) }
    unsafe { *vtable.add(index) }
}
