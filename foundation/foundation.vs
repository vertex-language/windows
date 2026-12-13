// The base every other `windows` package builds on (`windows/foundation`):
// handle and scalar types, geometry, GUIDs, errors, and UTF-16 strings.

package foundation

/// Win32's `BOOL`: nonzero is true.
public type BOOL = int32

public const TRUE: BOOL = 1
public const FALSE: BOOL = 0

/// Converts a `BOOL` to `bool`.
public func isTrue(b: BOOL) -> bool { b != 0 }

/// Converts a `bool` to a `BOOL`.
public func toBool(b: bool) -> BOOL { if b { TRUE } else { FALSE } }
