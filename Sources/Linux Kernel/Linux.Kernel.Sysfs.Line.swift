#if os(Linux)
    extension Linux.Kernel.Sysfs {

        internal struct Line {
            var bytes = InlineArray<4096, UInt8>(repeating: 0)
            var count = 0
        }
    }

    extension Linux.Kernel.Sysfs.Line {

        var integer: Int? {
            var number = Linux.Kernel.Sysfs.Number()
            var isNegative = false
            forEachByte { byte in
                if byte == UInt8(ascii: "-"), number.isEmpty, !isNegative {
                    isNegative = true
                } else {
                    number.append(byte)
                }
            }
            guard let value = number.value, let magnitude = Int(exactly: value) else { return nil }
            return isNegative ? 0 &- magnitude : magnitude
        }

        func value(named name: Swift::String) -> UInt? {
            var expected = name.utf8.makeIterator()
            var number = Linux.Kernel.Sysfs.Number()
            var isNamed = true
            forEachByte { byte in
                if let next = expected.next() {
                    if next != byte { isNamed = false }
                } else if Linux.Kernel.Sysfs.Number.digit(byte) != nil {
                    number.append(byte)
                }
            }
            return isNamed ? number.value : nil
        }

        func forEachListed(_ body: (UInt) -> Void) {
            var lower: UInt?
            var number = Linux.Kernel.Sysfs.Number()

            func finish() {
                if let last = number.value, case let first = lower ?? last, first <= last {
                    for value in first...last { body(value) }
                }
                lower = nil
                number = Linux.Kernel.Sysfs.Number()
            }

            forEachByte { byte in
                if byte == UInt8(ascii: ",") {
                    finish()
                } else if byte == UInt8(ascii: "-"), lower == nil, let value = number.value {
                    lower = value
                    number = Linux.Kernel.Sysfs.Number()
                } else {
                    number.append(byte)
                }
            }
            finish()
        }

        private func forEachByte(_ body: (UInt8) -> Void) {
            for index in bytes.indices {
                let byte = bytes[index]
                guard index < count, byte != UInt8(ascii: "\n") else { return }
                if byte != UInt8(ascii: " ") { body(byte) }
            }
        }
    }
#endif
