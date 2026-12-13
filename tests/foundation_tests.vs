// Foundation: UTF-16 strings, message parameter packing, errors, and the
// layout of every Win32 struct (checked on any 64-bit target).

package windows_tests

import { sizeOf } from "mem"
import {
    GUID, POINT, RECT, Error, E_FAIL, toWide, fromWide, loword, hiword, xFromLparam,
    yFromLparam,
} from "windows/foundation"
import {
    MSG, WNDCLASSEXW, MONITORINFOEXW, DEVMODEW, RAWINPUT, RAWINPUTDEVICE, CREATESTRUCTW,
    TRACKMOUSEEVENT, WINDOWPOS, FLASHWINFO, MINMAXINFO, scaleFactor,
} from "windows/user"
import { PAINTSTRUCT, rgb } from "windows/gdi"
import { MARGINS } from "windows/dwm"
import { COMDLG_FILTERSPEC } from "windows/shell"

@test
func wideStringsRoundTrip() {
    let text = "héllo, wörld 🎉"
    let wide = toWide(text)
    assertEq(wide[wide.len() - 1], 0)
    assertEq(fromWide(&wide), text)
    // A surrogate pair is two units.
    assertEq(toWide("🎉").len(), 3)
    // Text stops at the first nul.
    let units: [uint16; 4] = [0x41, 0x42, 0, 0x43]
    assertEq(fromWide(&units), "AB")
}

@test
func messageParametersUnpack() {
    assertEq(loword(0x1234_5678), 0x5678)
    assertEq(hiword(0x1234_5678), 0x1234)
    // Coordinates are signed: a point left of or above the client area.
    let l: int = ((-5 as int16) as uint16 as int) | (7 << 16)
    assertEq(xFromLparam(l), -5)
    assertEq(yFromLparam(l), 7)
    let m: int = 300 | (((-2 as int16) as uint16 as int) << 16)
    assertEq(xFromLparam(m), 300)
    assertEq(yFromLparam(m), -2)
}

@test
func errorsCarryHresultsAndWin32Codes() {
    let denied = Error.fromWin32(5)
    assertEq(denied.hresult() as uint32, 0x8007_0005)
    assertEq(denied.win32(), Some(5))
    assertEq(Error.fromHresult(E_FAIL).win32(), None)
    assertEq(Error.fromWin32(0).hresult(), 0)
}

@test
func geometryAndColors() {
    let r = RECT { left: 10, top: 20, right: 110, bottom: 70 }
    assertEq(r.width(), 100)
    assertEq(r.height(), 50)
    assertEq(rgb(1, 2, 3), 0x0003_0201)
    assertEq(scaleFactor(96), 1.0)
    assertEq(scaleFactor(144), 1.5)
}

/// Sizes as the Windows SDK's headers give them for x64.
@test
func structLayoutsMatchWin64() {
    assertEq(sizeOf<GUID>(), 16)
    assertEq(sizeOf<POINT>(), 8)
    assertEq(sizeOf<RECT>(), 16)
    assertEq(sizeOf<MSG>(), 48)
    assertEq(sizeOf<WNDCLASSEXW>(), 80)
    assertEq(sizeOf<CREATESTRUCTW>(), 80)
    assertEq(sizeOf<MINMAXINFO>(), 40)
    assertEq(sizeOf<WINDOWPOS>(), 40)
    assertEq(sizeOf<FLASHWINFO>(), 32)
    assertEq(sizeOf<TRACKMOUSEEVENT>(), 24)
    assertEq(sizeOf<RAWINPUTDEVICE>(), 16)
    assertEq(sizeOf<RAWINPUT>(), 48)
    assertEq(sizeOf<MONITORINFOEXW>(), 104)
    assertEq(sizeOf<DEVMODEW>(), 220)
    assertEq(sizeOf<PAINTSTRUCT>(), 72)
    assertEq(sizeOf<MARGINS>(), 16)
    assertEq(sizeOf<COMDLG_FILTERSPEC>(), 16)
}

@cfg(target_os = "windows")
@test
func errorsDescribeThemselves() {
    let denied = Error.fromWin32(5)
    assertEq(denied.message(), "Access is denied.")
    assertEq(format("{}", denied), "Access is denied. (0x80070005)")
}
