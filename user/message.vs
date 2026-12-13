// Messages and the message loop.

package user

import { HWND, HANDLE, WPARAM, LPARAM, LRESULT, BOOL, POINT } from "windows/foundation"

@repr(C)
@derive(Clone, Copy, Debug, Default)
public struct MSG {
    public hwnd: HWND
    public message: uint32
    public wParam: WPARAM
    public lParam: LPARAM
    public time: uint32
    public pt: POINT
    public lPrivate: uint32
}

public const PM_NOREMOVE: uint32 = 0x0000
public const PM_REMOVE: uint32 = 0x0001
public const PM_NOYIELD: uint32 = 0x0002

public const QS_KEY: uint32 = 0x0001
public const QS_MOUSEMOVE: uint32 = 0x0002
public const QS_MOUSEBUTTON: uint32 = 0x0004
public const QS_POSTMESSAGE: uint32 = 0x0008
public const QS_TIMER: uint32 = 0x0010
public const QS_PAINT: uint32 = 0x0020
public const QS_SENDMESSAGE: uint32 = 0x0040
public const QS_HOTKEY: uint32 = 0x0080
public const QS_ALLPOSTMESSAGE: uint32 = 0x0100
public const QS_RAWINPUT: uint32 = 0x0400
public const QS_MOUSE: uint32 = 0x0006
public const QS_INPUT: uint32 = 0x0407
public const QS_ALLEVENTS: uint32 = 0x04BF
public const QS_ALLINPUT: uint32 = 0x04FF

public const MWMO_WAITALL: uint32 = 0x0001
public const MWMO_ALERTABLE: uint32 = 0x0002
public const MWMO_INPUTAVAILABLE: uint32 = 0x0004

public const WM_NULL: uint32 = 0x0000
public const WM_CREATE: uint32 = 0x0001
public const WM_DESTROY: uint32 = 0x0002
public const WM_MOVE: uint32 = 0x0003
public const WM_SIZE: uint32 = 0x0005
public const WM_ACTIVATE: uint32 = 0x0006
public const WM_SETFOCUS: uint32 = 0x0007
public const WM_KILLFOCUS: uint32 = 0x0008
public const WM_ENABLE: uint32 = 0x000A
public const WM_SETTEXT: uint32 = 0x000C
public const WM_PAINT: uint32 = 0x000F
public const WM_CLOSE: uint32 = 0x0010
public const WM_QUIT: uint32 = 0x0012
public const WM_ERASEBKGND: uint32 = 0x0014
public const WM_SHOWWINDOW: uint32 = 0x0018
public const WM_SETTINGCHANGE: uint32 = 0x001A
public const WM_ACTIVATEAPP: uint32 = 0x001C
public const WM_SETCURSOR: uint32 = 0x0020
public const WM_MOUSEACTIVATE: uint32 = 0x0021
public const WM_GETMINMAXINFO: uint32 = 0x0024
public const WM_WINDOWPOSCHANGING: uint32 = 0x0046
public const WM_WINDOWPOSCHANGED: uint32 = 0x0047
public const WM_DISPLAYCHANGE: uint32 = 0x007E
public const WM_GETICON: uint32 = 0x007F
public const WM_SETICON: uint32 = 0x0080
public const WM_NCCREATE: uint32 = 0x0081
public const WM_NCDESTROY: uint32 = 0x0082
public const WM_NCCALCSIZE: uint32 = 0x0083
public const WM_NCHITTEST: uint32 = 0x0084
public const WM_NCACTIVATE: uint32 = 0x0086
public const WM_INPUT: uint32 = 0x00FF
public const WM_KEYDOWN: uint32 = 0x0100
public const WM_KEYUP: uint32 = 0x0101
public const WM_CHAR: uint32 = 0x0102
public const WM_DEADCHAR: uint32 = 0x0103
public const WM_SYSKEYDOWN: uint32 = 0x0104
public const WM_SYSKEYUP: uint32 = 0x0105
public const WM_SYSCHAR: uint32 = 0x0106
public const WM_UNICHAR: uint32 = 0x0109
public const WM_IME_STARTCOMPOSITION: uint32 = 0x010D
public const WM_IME_ENDCOMPOSITION: uint32 = 0x010E
public const WM_IME_COMPOSITION: uint32 = 0x010F
public const WM_COMMAND: uint32 = 0x0111
public const WM_SYSCOMMAND: uint32 = 0x0112
public const WM_TIMER: uint32 = 0x0113
public const WM_MOUSEMOVE: uint32 = 0x0200
public const WM_LBUTTONDOWN: uint32 = 0x0201
public const WM_LBUTTONUP: uint32 = 0x0202
public const WM_LBUTTONDBLCLK: uint32 = 0x0203
public const WM_RBUTTONDOWN: uint32 = 0x0204
public const WM_RBUTTONUP: uint32 = 0x0205
public const WM_RBUTTONDBLCLK: uint32 = 0x0206
public const WM_MBUTTONDOWN: uint32 = 0x0207
public const WM_MBUTTONUP: uint32 = 0x0208
public const WM_MBUTTONDBLCLK: uint32 = 0x0209
public const WM_MOUSEWHEEL: uint32 = 0x020A
public const WM_XBUTTONDOWN: uint32 = 0x020B
public const WM_XBUTTONUP: uint32 = 0x020C
public const WM_XBUTTONDBLCLK: uint32 = 0x020D
public const WM_MOUSEHWHEEL: uint32 = 0x020E
public const WM_SIZING: uint32 = 0x0214
public const WM_CAPTURECHANGED: uint32 = 0x0215
public const WM_MOVING: uint32 = 0x0216
public const WM_ENTERSIZEMOVE: uint32 = 0x0231
public const WM_EXITSIZEMOVE: uint32 = 0x0232
public const WM_DROPFILES: uint32 = 0x0233
public const WM_IME_SETCONTEXT: uint32 = 0x0281
public const WM_IME_NOTIFY: uint32 = 0x0282
public const WM_MOUSEHOVER: uint32 = 0x02A1
public const WM_MOUSELEAVE: uint32 = 0x02A3
public const WM_DPICHANGED: uint32 = 0x02E0
public const WM_THEMECHANGED: uint32 = 0x031A
public const WM_CLIPBOARDUPDATE: uint32 = 0x031D
public const WM_DWMCOMPOSITIONCHANGED: uint32 = 0x031E
/// The first message number free for a window class's own use.
public const WM_USER: uint32 = 0x0400
/// The first message number free for an application's own use.
public const WM_APP: uint32 = 0x8000

public const SIZE_RESTORED: uint = 0
public const SIZE_MINIMIZED: uint = 1
public const SIZE_MAXIMIZED: uint = 2

public const WA_INACTIVE: uint = 0
public const WA_ACTIVE: uint = 1
public const WA_CLICKACTIVE: uint = 2

public const HTCLIENT: LRESULT = 1
public const HTCAPTION: LRESULT = 2

public const SC_MINIMIZE: uint = 0xF020
public const SC_MAXIMIZE: uint = 0xF030
public const SC_CLOSE: uint = 0xF060
public const SC_KEYMENU: uint = 0xF100
public const SC_RESTORE: uint = 0xF120

@cfg(target_os = "windows")
@link(name = "user32", kind = "dylib")
unsafe extern "C" {
    public func GetMessageW(msg: *mut MSG, hwnd: HWND, filterMin: uint32, filterMax: uint32) -> BOOL
    public func PeekMessageW(msg: *mut MSG, hwnd: HWND, filterMin: uint32, filterMax: uint32, removeMsg: uint32) -> BOOL
    public func TranslateMessage(msg: *const MSG) -> BOOL
    public func DispatchMessageW(msg: *const MSG) -> LRESULT
    public func PostMessageW(hwnd: HWND, msg: uint32, wParam: WPARAM, lParam: LPARAM) -> BOOL
    public func SendMessageW(hwnd: HWND, msg: uint32, wParam: WPARAM, lParam: LPARAM) -> LRESULT
    public func PostThreadMessageW(threadId: uint32, msg: uint32, wParam: WPARAM, lParam: LPARAM) -> BOOL
    public func PostQuitMessage(exitCode: int32)
    public func WaitMessage() -> BOOL
    public func MsgWaitForMultipleObjectsEx(count: uint32, handles: *const HANDLE, milliseconds: uint32, wakeMask: uint32, flags: uint32) -> uint32
    public func RegisterWindowMessageW(name: *const uint16) -> uint32
    public func GetMessageTime() -> int32
}
