// `IShellItem` and `IShellItemArray`.

package shell

import { transmute } from "mem"
import { nullMut } from "ptr"
import { GUID, HRESULT, Error, E_POINTER, check, toWide } from "windows/foundation"
import { Interface, ComPtr, vtableSlot } from "windows/com"
@cfg(target_os = "windows")
import { takeTaskString } from "windows/com"

/// `SIGDN_FILESYSPATH`: an item's file-system path.
public const SIGDN_FILESYSPATH: uint32 = 0x8005_8000
/// `SIGDN_NORMALDISPLAY`: an item's name as Explorer shows it.
public const SIGDN_NORMALDISPLAY: uint32 = 0x0000_0000

public const IID_IShellItem: GUID = GUID {
    data1: 0x43826D1E, data2: 0xE718, data3: 0x42EE,
    data4: [0xBC, 0x55, 0xA1, 0xE2, 0x61, 0xC3, 0x7B, 0xFE],
}

public const IID_IShellItemArray: GUID = GUID {
    data1: 0xB63EA76D, data2: 0x1F85, data3: 0x456F,
    data4: [0xA1, 0x9C, 0x48, 0x15, 0x9E, 0xFA, 0x85, 0x8B],
}

@cfg(target_os = "windows")
@link(name = "shell32", kind = "dylib")
unsafe extern "C" {
    public func SHCreateItemFromParsingName(path: *const uint16, bindContext: *mut c_void, iid: *const GUID, out: *mut *mut c_void) -> HRESULT
}

/// A file or folder, as the shell names it.
public struct IShellItem

implement Interface for IShellItem {
    func iid() -> GUID { IID_IShellItem }
}

implement IShellItem {
    /// The item at `path` (`SHCreateItemFromParsingName`).
    @cfg(target_os = "windows")
    public func fromPath(path: &string) raises Error -> ComPtr<IShellItem> {
        let wide = toWide(path)
        var out = nullMut<c_void>()
        check(unsafe { SHCreateItemFromParsingName(wide.asPtr(), nullMut<c_void>(), &IID_IShellItem as *const GUID, &mut out as *mut *mut c_void) })?
        unsafe { ComPtr.fromRaw(out) }.okOr(Error.fromHresult(E_POINTER))?
    }

    /// The item's name of kind `sigdn` (`IShellItem::GetDisplayName`, slot 5).
    @cfg(target_os = "windows")
    public func displayName(item: &ComPtr<IShellItem>, sigdn: uint32) raises Error -> string {
        let getDisplayName: extern "C" func(*mut c_void, uint32, *mut *mut uint16) -> HRESULT = unsafe { transmute(vtableSlot(item.asRaw(), 5)) }
        var name = nullMut<uint16>()
        check(getDisplayName(item.asRaw(), sigdn, &mut name as *mut *mut uint16))?
        unsafe { takeTaskString(name) }
    }

    /// The item's file-system path; fails for items that have none.
    @cfg(target_os = "windows")
    public func fileSystemPath(item: &ComPtr<IShellItem>) raises Error -> string {
        IShellItem.displayName(item, SIGDN_FILESYSPATH)?
    }
}

/// A list of shell items, as a multiple-selection open dialog returns.
public struct IShellItemArray

implement Interface for IShellItemArray {
    func iid() -> GUID { IID_IShellItemArray }
}

implement IShellItemArray {
    /// The number of items (`IShellItemArray::GetCount`, slot 7).
    public func count(items: &ComPtr<IShellItemArray>) raises Error -> uint32 {
        let getCount: extern "C" func(*mut c_void, *mut uint32) -> HRESULT = unsafe { transmute(vtableSlot(items.asRaw(), 7)) }
        var n: uint32 = 0
        check(getCount(items.asRaw(), &mut n as *mut uint32))?
        n
    }

    /// Item `index` (`IShellItemArray::GetItemAt`, slot 8).
    public func itemAt(items: &ComPtr<IShellItemArray>, index: uint32) raises Error -> ComPtr<IShellItem> {
        let getItemAt: extern "C" func(*mut c_void, uint32, *mut *mut c_void) -> HRESULT = unsafe { transmute(vtableSlot(items.asRaw(), 8)) }
        var out = nullMut<c_void>()
        check(getItemAt(items.asRaw(), index, &mut out as *mut *mut c_void))?
        unsafe { ComPtr.fromRaw(out) }.okOr(Error.fromHresult(E_POINTER))?
    }

    /// Every item's file-system path.
    @cfg(target_os = "windows")
    public func fileSystemPaths(items: &ComPtr<IShellItemArray>) raises Error -> Vec<string> {
        let n = IShellItemArray.count(items)?
        var paths: Vec<string> = Vec.withCapacity(n as uint)
        var i: uint32 = 0
        while i < n {
            let item = IShellItemArray.itemAt(items, i)?
            paths.push(IShellItem.fileSystemPath(&item)?)
            i += 1
        }
        paths
    }
}
