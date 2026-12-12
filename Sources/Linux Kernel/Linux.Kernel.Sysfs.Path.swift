#if os(Linux)
    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension Linux.Kernel.Sysfs {

        internal struct Path {
            var bytes = InlineArray<256, CChar>(repeating: 0)
            var count = 0
            var overflowed = false

            init(_ text: StaticString) {
                append(text)
            }

            mutating func append(_ text: StaticString) {
                text.withUTF8Buffer { buffer in
                    for unsafe byte in unsafe buffer { push(CChar(bitPattern: byte)) }
                }
            }

            mutating func append(_ value: Int) {
                if value < 0 { push(CChar(bitPattern: UInt8(ascii: "-"))) }
                var digits = InlineArray<20, CChar>(repeating: 0)
                var length = 0
                var remaining = value.magnitude
                repeat {
                    digits[length] = CChar(bitPattern: UInt8(ascii: "0") + UInt8(remaining % 10))
                    length += 1
                    remaining /= 10
                } while remaining > 0
                while length > 0 {
                    length -= 1
                    push(digits[length])
                }
            }

            private mutating func push(_ byte: CChar) {
                guard count < bytes.count - 1 else {
                    overflowed = true
                    return
                }
                bytes[count] = byte
                count += 1
            }
        }
    }
#endif
