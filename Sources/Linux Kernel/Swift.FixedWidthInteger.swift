extension FixedWidthInteger {

    /// The integer a typed kernel value stores in a C field of the same width and sign.
    @usableFromInline
    internal init<Value: RawRepresentable>(_ value: Value) where Value.RawValue == Self {
        self = value.rawValue
    }

    /// The bits of a typed kernel value stored in a C field of the same width and the other sign.
    @usableFromInline
    internal init<Value: RawRepresentable>(bitPattern value: Value)
    where Value.RawValue: FixedWidthInteger, Value.RawValue.Magnitude == Self.Magnitude {
        self.init(truncatingIfNeeded: value.rawValue)
    }
}
