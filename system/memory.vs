// Global memory, which clipboard data is passed in.

package system

import { HGLOBAL, BOOL } from "windows/foundation"

public const GMEM_FIXED: uint32 = 0x0000
public const GMEM_MOVEABLE: uint32 = 0x0002
public const GMEM_ZEROINIT: uint32 = 0x0040

@cfg(target_os = "windows")
@link(name = "kernel32", kind = "dylib")
unsafe extern "C" {
    public func GlobalAlloc(flags: uint32, bytes: uint) -> HGLOBAL
    public func GlobalLock(mem: HGLOBAL) -> *mut c_void
    public func GlobalUnlock(mem: HGLOBAL) -> BOOL
    public func GlobalSize(mem: HGLOBAL) -> uint
    public func GlobalFree(mem: HGLOBAL) -> HGLOBAL
}
