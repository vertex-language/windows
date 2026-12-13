// Thread and process ids, events, and waits.

package system

import { HANDLE, BOOL } from "windows/foundation"

public const INFINITE: uint32 = 0xFFFF_FFFF
public const WAIT_OBJECT_0: uint32 = 0
public const WAIT_ABANDONED_0: uint32 = 0x80
public const WAIT_IO_COMPLETION: uint32 = 0xC0
public const WAIT_TIMEOUT: uint32 = 258
public const WAIT_FAILED: uint32 = 0xFFFF_FFFF

@cfg(target_os = "windows")
@link(name = "kernel32", kind = "dylib")
unsafe extern "C" {
    public func GetCurrentThreadId() -> uint32
    public func GetCurrentProcessId() -> uint32
    public func CreateEventW(attributes: *mut c_void, manualReset: BOOL, initialState: BOOL, name: *const uint16) -> HANDLE
    public func SetEvent(event: HANDLE) -> BOOL
    public func ResetEvent(event: HANDLE) -> BOOL
    public func CloseHandle(handle: HANDLE) -> BOOL
    public func WaitForSingleObject(handle: HANDLE, milliseconds: uint32) -> uint32
    public func WaitForMultipleObjects(count: uint32, handles: *const HANDLE, waitAll: BOOL, milliseconds: uint32) -> uint32
    public func Sleep(milliseconds: uint32)
}
