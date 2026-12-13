// COM and the shell: apartments, `ComPtr` reference counting and casts,
// shell items, and setting up a file dialog without showing it.

package windows_tests

@cfg(target_os = "windows")
import { Apartment, ComPtr, IUnknown, REGDB_E_CLASSNOTREG, CLASS_E_CLASSNOTAVAILABLE } from "windows/com"
@cfg(target_os = "windows")
import {
    IShellItem, IFileDialog, IFileOpenDialog, IFileSaveDialog, FOS_PICKFOLDERS,
    FOS_FORCEFILESYSTEM, FOS_OVERWRITEPROMPT,
} from "windows/shell"

@cfg(target_os = "windows")
@test
func apartmentsNest() {
    let outer = Apartment.singleThreaded().unwrap()
    let inner = Apartment.singleThreaded().unwrap()
    // Another model on a thread that has one is refused.
    assert(Apartment.multiThreaded().isErr())
    drop(inner)
    drop(outer)
}

@cfg(target_os = "windows")
@test
func shellItemsResolvePaths() {
    let _com = Apartment.singleThreaded().unwrap()
    let item = IShellItem.fromPath("C:\\Windows").unwrap()
    assertEq(IShellItem.fileSystemPath(&item).unwrap(), "C:\\Windows")
    let copy = item.clone()
    assert(copy == item)
    let unknown: ComPtr<IUnknown> = item.cast().unwrap()
    let back: ComPtr<IShellItem> = unknown.cast().unwrap()
    assertEq(IShellItem.fileSystemPath(&back).unwrap(), "C:\\Windows")
    assert(IShellItem.fromPath("C:\\no\\such\\path").isErr())
}

@cfg(target_os = "windows")
@test
func fileDialogsConfigure() {
    let _com = Apartment.singleThreaded().unwrap()
    let open = match IFileOpenDialog.create() {
        Ok(d) => d
        // Server Core has no file dialogs.
        Err(e) if e.hresult() == REGDB_E_CLASSNOTREG || e.hresult() == CLASS_E_CLASSNOTAVAILABLE => {
            println("skipped: no file dialogs on this system ({})", e)
            return
        }
        Err(e) => panic("IFileOpenDialog: {}", e)
    }
    IFileDialog.addOptions(&open, FOS_PICKFOLDERS | FOS_FORCEFILESYSTEM).unwrap()
    let options = IFileDialog.options(&open).unwrap()
    assert((options & FOS_PICKFOLDERS) != 0)
    IFileDialog.setTitle(&open, "Pick a folder").unwrap()
    IFileDialog.setOkButtonLabel(&open, "Use").unwrap()
    let folder = IShellItem.fromPath("C:\\Windows").unwrap()
    IFileDialog.setFolder(&open, &folder).unwrap()
    // Seen through its base interface.
    let base: ComPtr<IFileDialog> = open.cast().unwrap()
    assert((IFileDialog.options(&base).unwrap() & FOS_PICKFOLDERS) != 0)

    let save = IFileSaveDialog.create().unwrap()
    let types = [(String.from("Text"), String.from("*.txt")), (String.from("All files"), String.from("*.*"))]
    IFileDialog.setFileTypes(&save, &types).unwrap()
    IFileDialog.setFileTypeIndex(&save, 1).unwrap()
    IFileDialog.setDefaultExtension(&save, "txt").unwrap()
    IFileDialog.setFileName(&save, "notes.txt").unwrap()
    assert((IFileDialog.options(&save).unwrap() & FOS_OVERWRITEPROMPT) != 0)
}
