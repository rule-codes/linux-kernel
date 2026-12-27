extension FixedWidthInteger where Self: UnsignedInteger {

    package init?(digits: some Swift.Collection<UInt8>, radix: Self = 10) {
        guard !digits.isEmpty else { return nil }
        var value: Self = 0
        for byte in digits {
            let digit: UInt8
            switch byte {
            case UInt8(ascii: "0")...UInt8(ascii: "9"): digit = byte &- UInt8(ascii: "0")
            case UInt8(ascii: "a")...UInt8(ascii: "z"): digit = byte &- UInt8(ascii: "a") &+ 10
            case UInt8(ascii: "A")...UInt8(ascii: "Z"): digit = byte &- UInt8(ascii: "A") &+ 10
            default: return nil
            }
            guard digit < radix else { return nil }
            let (product, multiplied) = value.multipliedReportingOverflow(by: radix)
            let (sum, added) = product.addingReportingOverflow(Self(truncatingIfNeeded: digit))
            guard !multiplied, !added else { return nil }
            value = sum
        }
        self = value
    }
}
