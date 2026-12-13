// The common file dialogs: `IFileDialog`, `IFileOpenDialog` and
// `IFileSaveDialog`. Create one, set it up, `show` it, then read the result.

package shell

import { transmute } from "mem"
import { nullMut } from "ptr"
import { HWND, GUID, HRESULT, Error, E_POINTER, ERROR_CANCELLED, check, toWide } from "windows/foundation"
import { Interface, ComPtr, vtableSlot } from "windows/com"

// `FILEOPENDIALOGOPTIONS`
public const FOS_OVERWRITEPROMPT: uint32 = 0x0000_0002
public const FOS_STRICTFILETYPES: uint32 = 0x0000_0004
public const FOS_NOCHANGEDIR: uint32 = 0x0000_0008
public const FOS_PICKFOLDERS: uint32 = 0x0000_0020
public const FOS_FORCEFILESYSTEM: uint32 = 0x0000_0040
public const FOS_ALLOWMULTISELECT: uint32 = 0x0000_0200
public const FOS_PATHMUSTEXIST: uint32 = 0x0000_0800
public const FOS_FILEMUSTEXIST: uint32 = 0x0000_1000
public const FOS_CREATEPROMPT: uint32 = 0x0000_2000
public const FOS_NOREADONLYRETURN: uint32 = 0x0000_8000
public const FOS_DONTADDTORECENT: uint32 = 0x0200_0000
public const FOS_FORCESHOWHIDDEN: uint32 = 0x1000_0000

public const CLSID_FileOpenDialog: GUID = GUID {
    data1: 0xDC1C5A9C, data2: 0xE88A, data3: 0x4DDE,
    data4: [0xA5, 0xA1, 0x60, 0xF8, 0x2A, 0x20, 0xAE, 0xF7],
}

public const CLSID_FileSaveDialog: GUID = GUID {
    data1: 0xC0B4E2F3, data2: 0xBA21, data3: 0x4773,
    data4: [0x8D, 0xBA, 0x33, 0x5E, 0xC9, 0x46, 0xEB, 0x8B],
}

public const IID_IFileDialog: GUID = GUID {
    data1: 0x42F85136, data2: 0xDB7E, data3: 0x439C,
    data4: [0x85, 0xF1, 0xE4, 0x07, 0x5D, 0x13, 0x5F, 0xC8],
}

public const IID_IFileOpenDialog: GUID = GUID {
    data1: 0xD57C7288, data2: 0xD4AD, data3: 0x4768,
    data4: [0xBE, 0x02, 0x9D, 0x96, 0x95, 0x32, 0xD9, 0x60],
}

public const IID_IFileSaveDialog: GUID = GUID {
    data1: 0x84BCCD23, data2: 0x5FDE, data3: 0x4CDB,
    data4: [0xAE, 0xA4, 0xAF, 0x64, 0xB8, 0x3D, 0x78, 0xAB],
}

/// A file type filter: a label (`"Images"`) and its patterns (`"*.png;*.jpg"`).
@repr(C)
public struct COMDLG_FILTERSPEC {
    public pszName: *const uint16
    public pszSpec: *const uint16
}

/// `IFileDialog` and the interfaces derived from it, which share its methods.
public trait FileDialog: Interface {}

public struct IFileDialog
public struct IFileOpenDialog
public struct IFileSaveDialog

implement Interface for IFileDialog {
    func iid() -> GUID { IID_IFileDialog }
}
implement Interface for IFileOpenDialog {
    func iid() -> GUID { IID_IFileOpenDialog }
}
implement Interface for IFileSaveDialog {
    func iid() -> GUID { IID_IFileSaveDialog }
}
implement FileDialog for IFileDialog {}
implement FileDialog for IFileOpenDialog {}
implement FileDialog for IFileSaveDialog {}

// `IFileDialog`'s vtable, after `IUnknown` (0 to 2) and `IModalWindow::Show` (3).
const SHOW: uint = 3
const SET_FILE_TYPES: uint = 4
const SET_FILE_TYPE_INDEX: uint = 5
const SET_OPTIONS: uint = 9
const GET_OPTIONS: uint = 10
const SET_FOLDER: uint = 12
const SET_FILE_NAME: uint = 15
const SET_TITLE: uint = 17
const SET_OK_BUTTON_LABEL: uint = 18
const GET_RESULT: uint = 20
const SET_DEFAULT_EXTENSION: uint = 22
// `IFileOpenDialog`'s, after `IFileDialog`'s (4 to 26).
const GET_RESULTS: uint = 27

func callString<D: FileDialog>(dialog: &ComPtr<D>, slot: uint, text: &string) -> Result<(), Error> {
    let method: extern "C" func(*mut c_void, *const uint16) -> HRESULT = unsafe { transmute(vtableSlot(dialog.asRaw(), slot)) }
    let wide = toWide(text)
    check(method(dialog.asRaw(), wide.asPtr()))
}

implement IFileDialog {
    /// Shows the dialog, modal to `owner` (0 for none). `Ok(false)` if the
    /// user cancelled it.
    public func show<D: FileDialog>(dialog: &ComPtr<D>, owner: HWND) -> Result<bool, Error> {
        let show: extern "C" func(*mut c_void, HWND) -> HRESULT = unsafe { transmute(vtableSlot(dialog.asRaw(), SHOW)) }
        let hr = show(dialog.asRaw(), owner)
        if hr == Error.fromWin32(ERROR_CANCELLED).hresult() {
            return Ok(false)
        }
        check(hr)?
        Ok(true)
    }

    /// The dialog's `FOS_` options.
    public func options<D: FileDialog>(dialog: &ComPtr<D>) -> Result<uint32, Error> {
        let getOptions: extern "C" func(*mut c_void, *mut uint32) -> HRESULT = unsafe { transmute(vtableSlot(dialog.asRaw(), GET_OPTIONS)) }
        var flags: uint32 = 0
        check(getOptions(dialog.asRaw(), &mut flags as *mut uint32))?
        Ok(flags)
    }

    /// Replaces the dialog's `FOS_` options.
    public func setOptions<D: FileDialog>(dialog: &ComPtr<D>, flags: uint32) -> Result<(), Error> {
        let setOptions: extern "C" func(*mut c_void, uint32) -> HRESULT = unsafe { transmute(vtableSlot(dialog.asRaw(), SET_OPTIONS)) }
        check(setOptions(dialog.asRaw(), flags))
    }

    /// Adds `flags` to the dialog's default options.
    public func addOptions<D: FileDialog>(dialog: &ComPtr<D>, flags: uint32) -> Result<(), Error> {
        let current = IFileDialog.options(dialog)?
        IFileDialog.setOptions(dialog, current | flags)
    }

    /// The file type filters, as (label, patterns) pairs, such as
    /// `("Images", "*.png;*.jpg")`.
    public func setFileTypes<D: FileDialog>(dialog: &ComPtr<D>, types: &[(string, string)]) -> Result<(), Error> {
        var wide: Vec<(Vec<uint16>, Vec<uint16>)> = Vec.withCapacity(types.len())
        for t in types {
            wide.push((toWide(&t.0), toWide(&t.1)))
        }
        var specs: Vec<COMDLG_FILTERSPEC> = Vec.withCapacity(types.len())
        for w in &wide {
            specs.push(COMDLG_FILTERSPEC { pszName: w.0.asPtr(), pszSpec: w.1.asPtr() })
        }
        let setFileTypes: extern "C" func(*mut c_void, uint32, *const COMDLG_FILTERSPEC) -> HRESULT = unsafe { transmute(vtableSlot(dialog.asRaw(), SET_FILE_TYPES)) }
        check(setFileTypes(dialog.asRaw(), specs.len() as uint32, specs.asPtr()))
    }

    /// Selects filter `index`, counting from 1.
    public func setFileTypeIndex<D: FileDialog>(dialog: &ComPtr<D>, index: uint32) -> Result<(), Error> {
        let setIndex: extern "C" func(*mut c_void, uint32) -> HRESULT = unsafe { transmute(vtableSlot(dialog.asRaw(), SET_FILE_TYPE_INDEX)) }
        check(setIndex(dialog.asRaw(), index))
    }

    /// Opens the dialog in `folder`.
    public func setFolder<D: FileDialog>(dialog: &ComPtr<D>, folder: &ComPtr<IShellItem>) -> Result<(), Error> {
        let setFolder: extern "C" func(*mut c_void, *mut c_void) -> HRESULT = unsafe { transmute(vtableSlot(dialog.asRaw(), SET_FOLDER)) }
        check(setFolder(dialog.asRaw(), folder.asRaw()))
    }

    public func setFileName<D: FileDialog>(dialog: &ComPtr<D>, name: &string) -> Result<(), Error> {
        callString(dialog, SET_FILE_NAME, name)
    }

    public func setTitle<D: FileDialog>(dialog: &ComPtr<D>, title: &string) -> Result<(), Error> {
        callString(dialog, SET_TITLE, title)
    }

    public func setOkButtonLabel<D: FileDialog>(dialog: &ComPtr<D>, label: &string) -> Result<(), Error> {
        callString(dialog, SET_OK_BUTTON_LABEL, label)
    }

    /// The extension added to a typed name without one (`"txt"`, no dot).
    public func setDefaultExtension<D: FileDialog>(dialog: &ComPtr<D>, extension: &string) -> Result<(), Error> {
        callString(dialog, SET_DEFAULT_EXTENSION, extension)
    }

    /// The chosen item, after `show` returned `Ok(true)`.
    public func result<D: FileDialog>(dialog: &ComPtr<D>) -> Result<ComPtr<IShellItem>, Error> {
        let getResult: extern "C" func(*mut c_void, *mut *mut c_void) -> HRESULT = unsafe { transmute(vtableSlot(dialog.asRaw(), GET_RESULT)) }
        var out = nullMut<c_void>()
        check(getResult(dialog.asRaw(), &mut out as *mut *mut c_void))?
        unsafe { ComPtr.fromRaw(out) }.okOr(Error.fromHresult(E_POINTER))
    }
}

implement IFileOpenDialog {
    /// A new open dialog (`CLSID_FileOpenDialog`).
    @cfg(target_os = "windows")
    public func create() -> Result<ComPtr<IFileOpenDialog>, Error> {
        ComPtr.create(&CLSID_FileOpenDialog)
    }

    /// Every chosen item, for a dialog with `FOS_ALLOWMULTISELECT`.
    public func results(dialog: &ComPtr<IFileOpenDialog>) -> Result<ComPtr<IShellItemArray>, Error> {
        let getResults: extern "C" func(*mut c_void, *mut *mut c_void) -> HRESULT = unsafe { transmute(vtableSlot(dialog.asRaw(), GET_RESULTS)) }
        var out = nullMut<c_void>()
        check(getResults(dialog.asRaw(), &mut out as *mut *mut c_void))?
        unsafe { ComPtr.fromRaw(out) }.okOr(Error.fromHresult(E_POINTER))
    }
}

implement IFileSaveDialog {
    /// A new save dialog (`CLSID_FileSaveDialog`).
    @cfg(target_os = "windows")
    public func create() -> Result<ComPtr<IFileSaveDialog>, Error> {
        ComPtr.create(&CLSID_FileSaveDialog)
    }
}
