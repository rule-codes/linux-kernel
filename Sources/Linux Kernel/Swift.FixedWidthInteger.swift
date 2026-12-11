extension FixedWidthInteger {

    @usableFromInline
    internal init<Value: RawRepresentable>(_ value: Value) where Value.RawValue == Self {
        self = value.rawValue
    }

    @usableFromInline
    internal init<Value: RawRepresentable>(bitPattern value: Value)
    where Value.RawValue: FixedWidthInteger, Value.RawValue.Magnitude == Self.Magnitude {
        self.init(truncatingIfNeeded: value.rawValue)
    }
}
