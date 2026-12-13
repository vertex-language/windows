// Painting (`windows/gdi`): the paint cycle, device contexts, and brushes.
// GPU rendering doesn't go through GDI; a window still paints its
// background, or validates its update region, here.

package gdi

import { COLORREF } from "windows/foundation"

/// `RGB(r, g, b)`.
public func rgb(r: uint8, g: uint8, b: uint8) -> COLORREF {
    r as uint32 | ((g as uint32) << 8) | ((b as uint32) << 16)
}
