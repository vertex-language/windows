// `GUID`: the 128-bit identifiers COM names classes and interfaces with.

package foundation

@repr(C)
@derive(Clone, Copy, PartialEq, Debug)
public struct GUID {
    public data1: uint32
    public data2: uint16
    public data3: uint16
    public data4: [uint8; 8]
}

implement GUID {
    /// The GUID written `{data1-data2-data3-data4[0..2]-data4[2..8]}`.
    public func new(data1: uint32, data2: uint16, data3: uint16, data4: [uint8; 8]) -> GUID {
        GUID { data1, data2, data3, data4 }
    }
}
