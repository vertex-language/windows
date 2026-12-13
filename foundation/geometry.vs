// `POINT`, `SIZE` and `RECT`, laid out as Win32 lays them out.

package foundation

@repr(C)
@derive(Clone, Copy, PartialEq, Debug, Default)
public struct POINT {
    public x: int32
    public y: int32
}

@repr(C)
@derive(Clone, Copy, PartialEq, Debug, Default)
public struct SIZE {
    public cx: int32
    public cy: int32
}

@repr(C)
@derive(Clone, Copy, PartialEq, Debug, Default)
public struct RECT {
    public left: int32
    public top: int32
    public right: int32
    public bottom: int32
}

implement RECT {
    public func width(&self) -> int32 { self.right - self.left }
    public func height(&self) -> int32 { self.bottom - self.top }
}
