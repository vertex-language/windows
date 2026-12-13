// UTF-16 strings, as Win32's `W` functions take and return them.

package foundation

import { fromRawParts } from "slice"

/// `s` as a nul-terminated UTF-16 string, for a `*const uint16` argument:
/// pass `toWide(s).asPtr()`, keeping the vector alive for the call.
public func toWide(s: &string) -> Vec<uint16> {
    var out: Vec<uint16> = Vec.withCapacity(s.len() + 1)
    for unit in s.encodeUtf16() {
        out.push(unit)
    }
    out.push(0)
    out
}

/// The text in `units`, up to the first nul if there is one. Unpaired
/// surrogates become U+FFFD.
public func fromWide(units: &[uint16]) -> string {
    var n = 0
    while n < units.len() && units[n] != 0 {
        n += 1
    }
    String.fromUtf16Lossy(&units[..n])
}

/// The nul-terminated UTF-16 string at `p`; empty if `p` is null.
public unsafe func fromWidePtr(p: *const uint16) -> string {
    if p.isNull() {
        return String.new()
    }
    var n = 0
    while unsafe { *p.add(n) } != 0 {
        n += 1
    }
    fromWide(unsafe { fromRawParts(p, n) })
}
