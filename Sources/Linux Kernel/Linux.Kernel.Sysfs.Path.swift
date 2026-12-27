#if os(Linux)
    extension Linux.Kernel.Sysfs {

        internal struct Path {
            private(set) var bytes = InlineArray<256, CChar>(repeating: 0)
            private var count = 0
            private(set) var overflowed = false

            init(_ text: Swift::String) {
                append(text)
            }
        }
    }

    extension Linux.Kernel.Sysfs.Path {

        private static let limit = 255

        mutating func append(_ text: Swift::String) {
            for byte in text.utf8 { push(CChar(bitPattern: byte)) }
        }

        mutating func append(_ value: UInt) {
            append(value.description)
        }

        private mutating func push(_ byte: CChar) {
            guard count < Self.limit else {
                overflowed = true
                return
            }
            bytes[count] = byte
            count += 1
        }
    }
#endif
