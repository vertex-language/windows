// Keyboard and mouse input: virtual keys, capture and tracking, the cursor
// position, and raw input (unaccelerated mouse deltas).

package user

import { HWND, HANDLE, WPARAM, BOOL, POINT, RECT } from "windows/foundation"

// Virtual keys. Letters and digits are their ASCII uppercase codes
// (`'A'` is 0x41, `'0'` is 0x30).
public const VK_LBUTTON: uint32 = 0x01
public const VK_RBUTTON: uint32 = 0x02
public const VK_CANCEL: uint32 = 0x03
public const VK_MBUTTON: uint32 = 0x04
public const VK_XBUTTON1: uint32 = 0x05
public const VK_XBUTTON2: uint32 = 0x06
public const VK_BACK: uint32 = 0x08
public const VK_TAB: uint32 = 0x09
public const VK_CLEAR: uint32 = 0x0C
public const VK_RETURN: uint32 = 0x0D
public const VK_SHIFT: uint32 = 0x10
public const VK_CONTROL: uint32 = 0x11
public const VK_MENU: uint32 = 0x12
public const VK_PAUSE: uint32 = 0x13
public const VK_CAPITAL: uint32 = 0x14
public const VK_ESCAPE: uint32 = 0x1B
public const VK_SPACE: uint32 = 0x20
public const VK_PRIOR: uint32 = 0x21
public const VK_NEXT: uint32 = 0x22
public const VK_END: uint32 = 0x23
public const VK_HOME: uint32 = 0x24
public const VK_LEFT: uint32 = 0x25
public const VK_UP: uint32 = 0x26
public const VK_RIGHT: uint32 = 0x27
public const VK_DOWN: uint32 = 0x28
public const VK_SNAPSHOT: uint32 = 0x2C
public const VK_INSERT: uint32 = 0x2D
public const VK_DELETE: uint32 = 0x2E
public const VK_LWIN: uint32 = 0x5B
public const VK_RWIN: uint32 = 0x5C
public const VK_APPS: uint32 = 0x5D
public const VK_NUMPAD0: uint32 = 0x60
public const VK_NUMPAD9: uint32 = 0x69
public const VK_MULTIPLY: uint32 = 0x6A
public const VK_ADD: uint32 = 0x6B
public const VK_SEPARATOR: uint32 = 0x6C
public const VK_SUBTRACT: uint32 = 0x6D
public const VK_DECIMAL: uint32 = 0x6E
public const VK_DIVIDE: uint32 = 0x6F
public const VK_F1: uint32 = 0x70
public const VK_F12: uint32 = 0x7B
public const VK_F24: uint32 = 0x87
public const VK_NUMLOCK: uint32 = 0x90
public const VK_SCROLL: uint32 = 0x91
public const VK_LSHIFT: uint32 = 0xA0
public const VK_RSHIFT: uint32 = 0xA1
public const VK_LCONTROL: uint32 = 0xA2
public const VK_RCONTROL: uint32 = 0xA3
public const VK_LMENU: uint32 = 0xA4
public const VK_RMENU: uint32 = 0xA5
public const VK_OEM_1: uint32 = 0xBA
public const VK_OEM_PLUS: uint32 = 0xBB
public const VK_OEM_COMMA: uint32 = 0xBC
public const VK_OEM_MINUS: uint32 = 0xBD
public const VK_OEM_PERIOD: uint32 = 0xBE
public const VK_OEM_2: uint32 = 0xBF
public const VK_OEM_3: uint32 = 0xC0
public const VK_OEM_4: uint32 = 0xDB
public const VK_OEM_5: uint32 = 0xDC
public const VK_OEM_6: uint32 = 0xDD
public const VK_OEM_7: uint32 = 0xDE
public const VK_OEM_102: uint32 = 0xE2

public const MAPVK_VK_TO_VSC: uint32 = 0
public const MAPVK_VSC_TO_VK: uint32 = 1
public const MAPVK_VK_TO_CHAR: uint32 = 2
public const MAPVK_VSC_TO_VK_EX: uint32 = 3

// Mouse message `WPARAM` flags.
public const MK_LBUTTON: WPARAM = 0x0001
public const MK_RBUTTON: WPARAM = 0x0002
public const MK_SHIFT: WPARAM = 0x0004
public const MK_CONTROL: WPARAM = 0x0008
public const MK_MBUTTON: WPARAM = 0x0010
public const MK_XBUTTON1: WPARAM = 0x0020
public const MK_XBUTTON2: WPARAM = 0x0040

/// `WM_XBUTTON*`'s high word of `WPARAM`.
public const XBUTTON1: uint16 = 0x0001
public const XBUTTON2: uint16 = 0x0002

/// One notch of a mouse wheel, in `WM_MOUSEWHEEL`'s units.
public const WHEEL_DELTA: int32 = 120

public const TME_HOVER: uint32 = 0x0000_0001
public const TME_LEAVE: uint32 = 0x0000_0002
public const TME_NONCLIENT: uint32 = 0x0000_0010
public const TME_CANCEL: uint32 = 0x8000_0000

@repr(C)
@derive(Clone, Copy, Debug, Default)
public struct TRACKMOUSEEVENT {
    public cbSize: uint32
    public dwFlags: uint32
    public hwndTrack: HWND
    public dwHoverTime: uint32
}

public const HID_USAGE_PAGE_GENERIC: uint16 = 0x01
public const HID_USAGE_GENERIC_MOUSE: uint16 = 0x02
public const HID_USAGE_GENERIC_KEYBOARD: uint16 = 0x06

public const RIDEV_REMOVE: uint32 = 0x0000_0001
public const RIDEV_NOLEGACY: uint32 = 0x0000_0030
public const RIDEV_INPUTSINK: uint32 = 0x0000_0100
public const RIDEV_DEVNOTIFY: uint32 = 0x0000_2000

public const RID_INPUT: uint32 = 0x1000_0003
public const RID_HEADER: uint32 = 0x1000_0005

public const RIM_TYPEMOUSE: uint32 = 0
public const RIM_TYPEKEYBOARD: uint32 = 1
public const RIM_TYPEHID: uint32 = 2

public const MOUSE_MOVE_RELATIVE: uint16 = 0x00
public const MOUSE_MOVE_ABSOLUTE: uint16 = 0x01

@repr(C)
@derive(Clone, Copy, Debug, Default)
public struct RAWINPUTDEVICE {
    public usUsagePage: uint16
    public usUsage: uint16
    public dwFlags: uint32
    public hwndTarget: HWND
}

@repr(C)
@derive(Clone, Copy, Debug, Default)
public struct RAWINPUTHEADER {
    public dwType: uint32
    public dwSize: uint32
    public hDevice: HANDLE
    public wParam: WPARAM
}

@repr(C)
@derive(Clone, Copy, Debug, Default)
public struct RAWMOUSE {
    public usFlags: uint16
    _reserved: uint16
    public usButtonFlags: uint16
    public usButtonData: uint16
    public ulRawButtons: uint32
    public lLastX: int32
    public lLastY: int32
    public ulExtraInformation: uint32
}

/// `RAWINPUT` for a mouse (`header.dwType == RIM_TYPEMOUSE`). Win32's
/// `RAWINPUT` is a union over device types; the mouse is the largest.
@repr(C)
@derive(Clone, Copy, Debug, Default)
public struct RAWINPUT {
    public header: RAWINPUTHEADER
    public mouse: RAWMOUSE
}

@cfg(target_os = "windows")
@link(name = "user32", kind = "dylib")
unsafe extern "C" {
    public func GetKeyState(virtKey: int32) -> int16
    public func GetAsyncKeyState(virtKey: int32) -> int16
    public func MapVirtualKeyW(code: uint32, mapType: uint32) -> uint32
    public func SetCapture(hwnd: HWND) -> HWND
    public func ReleaseCapture() -> BOOL
    public func GetCapture() -> HWND
    public func TrackMouseEvent(track: *mut TRACKMOUSEEVENT) -> BOOL
    public func GetCursorPos(point: *mut POINT) -> BOOL
    public func SetCursorPos(x: int32, y: int32) -> BOOL
    public func ClipCursor(rect: *const RECT) -> BOOL
    public func RegisterRawInputDevices(devices: *const RAWINPUTDEVICE, count: uint32, size: uint32) -> BOOL
    public func GetRawInputData(rawInput: HANDLE, command: uint32, data: *mut c_void, size: *mut uint32, headerSize: uint32) -> uint32
}

/// True while `virtKey` is held, as of the message being handled
/// (`GetKeyState`'s high bit).
@cfg(target_os = "windows")
public func isKeyDown(virtKey: uint32) -> bool {
    let state = unsafe { GetKeyState(virtKey as int32) }
    state < 0
}
