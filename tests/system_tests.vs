// System: the module handle, loading a DLL at run time, and events.

package windows_tests

@cfg(target_os = "windows")
import { FALSE, TRUE, toBool } from "windows/foundation"
@cfg(target_os = "windows")
import {
    currentModule, loadLibrary, procAddress, CreateEventW, SetEvent, ResetEvent, CloseHandle,
    WaitForSingleObject, GetCurrentThreadId, WAIT_OBJECT_0, WAIT_TIMEOUT,
} from "windows/system"
@cfg(target_os = "windows")
import { nullMut, null } from "ptr"

@cfg(target_os = "windows")
@test
func modulesAndProcAddresses() {
    assert(currentModule() != 0)
    let user32 = loadLibrary("user32.dll").unwrap()
    assert(!procAddress(user32, "GetDpiForSystem").isNull())
    assert(procAddress(user32, "NoSuchFunction").isNull())
    assert(loadLibrary("no-such-library.dll").unwrapErr().win32() == Some(126))
}

@cfg(target_os = "windows")
@test
func eventsSignalWaits() {
    let ev = unsafe { CreateEventW(nullMut<c_void>(), TRUE, FALSE, null<uint16>()) }
    assert(ev != 0)
    assertEq(unsafe { WaitForSingleObject(ev, 0) }, WAIT_TIMEOUT)
    unsafe { SetEvent(ev) }
    assertEq(unsafe { WaitForSingleObject(ev, 0) }, WAIT_OBJECT_0)
    unsafe { ResetEvent(ev) }
    assertEq(unsafe { WaitForSingleObject(ev, 0) }, WAIT_TIMEOUT)
    assert(unsafe { CloseHandle(ev) } != 0)
    assert(unsafe { GetCurrentThreadId() } != 0)
    assertEq(toBool(true), TRUE)
}
