// COM (`windows/com`): apartments, interfaces, and `ComPtr<T>`.
//
// An interface is a marker type implementing `Interface` (its IID); its
// methods are static functions on that type taking `&ComPtr<T>`, and call
// through the object's vtable by slot (`vtableSlot`). Interfaces that
// inherit from one another share methods through a trait bound, as
// `windows/shell`'s `FileDialog` does.

package com
