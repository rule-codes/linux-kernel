#if os(Linux)
    extension Linux.Kernel.Sysfs {

        internal struct Number {
            private(set) var isEmpty = true
            private(set) var value: UInt?
        }
    }

    extension Linux.Kernel.Sysfs.Number {

        static func digit(_ byte: UInt8) -> UInt? {
            byte >= UInt8(ascii: "0") && byte <= UInt8(ascii: "9") ? UInt(byte & 0x0F) : nil
        }

        mutating func append(_ byte: UInt8) {
            let previous = isEmpty ? 0 : value
            isEmpty = false
            value = nil
            guard let previous, let digit = Self.digit(byte) else { return }
            let (scaled, overflowScaled) = previous.multipliedReportingOverflow(by: 10)
            let (sum, overflowSum) = scaled.addingReportingOverflow(digit)
            if !overflowScaled, !overflowSum { value = sum }
        }
    }
#endif
