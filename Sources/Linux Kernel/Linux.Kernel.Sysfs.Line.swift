#if os(Linux)
    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension Linux.Kernel.Sysfs {

        internal struct Line {
            var bytes = InlineArray<4096, UInt8>(repeating: 0)
            var start = 0
            var end = 0

            init() {}

            init(_ text: Swift::String) {
                for byte in text.utf8 where end < bytes.count {
                    bytes[end] = byte
                    end += 1
                }
                trim()
            }

            mutating func trim() {
                var newline = start
                while newline < end, bytes[newline] != UInt8(ascii: "\n") { newline += 1 }
                end = newline
                while end > start, Self.isWhitespace(bytes[end - 1]) { end -= 1 }
                while start < end, Self.isWhitespace(bytes[start]) { start += 1 }
            }

            static func isWhitespace(_ byte: UInt8) -> Bool {
                byte == UInt8(ascii: " ") || (byte >= 0x09 && byte <= 0x0D)
            }

            func hasPrefix(_ text: StaticString) -> Bool {
                text.withUTF8Buffer { prefix in
                    guard prefix.count <= end - start else { return false }
                    var offset = 0
                    while offset < prefix.count {
                        guard unsafe prefix[offset] == bytes[start + offset] else { return false }
                        offset += 1
                    }
                    return true
                }
            }

            var integer: Int? { integer(from: start, to: end) }

            var digits: UInt? {
                var value: UInt = 0
                var found = false
                var index = start
                while index < end {
                    let byte = bytes[index]
                    index += 1
                    guard byte >= UInt8(ascii: "0"), byte <= UInt8(ascii: "9") else { continue }
                    let (scaled, overflowScaled) = value.multipliedReportingOverflow(by: 10)
                    let (sum, overflowSum) = scaled.addingReportingOverflow(UInt(byte - UInt8(ascii: "0")))
                    guard !overflowScaled, !overflowSum else { return nil }
                    value = sum
                    found = true
                }
                return found ? value : nil
            }

            func forEachListed(_ body: (Int) -> Void) {
                var partStart = start
                while partStart < end {
                    var partEnd = partStart
                    while partEnd < end, bytes[partEnd] != UInt8(ascii: ",") { partEnd += 1 }
                    listed(from: partStart, to: partEnd, body)
                    partStart = partEnd + 1
                }
            }

            private func listed(from lower: Int, to upper: Int, _ body: (Int) -> Void) {
                var hyphens = 0
                var hyphen = lower
                var index = lower
                while index < upper {
                    if bytes[index] == UInt8(ascii: "-") {
                        hyphens += 1
                        hyphen = index
                    }
                    index += 1
                }
                if hyphens == 1, hyphen > lower, hyphen < upper - 1,
                    let first = integer(from: lower, to: hyphen),
                    let last = integer(from: hyphen + 1, to: upper),
                    first <= last
                {
                    for value in first...last { body(value) }
                } else if let single = integer(from: lower, to: upper) {
                    body(single)
                }
            }

            private func integer(from lower: Int, to upper: Int) -> Int? {
                var index = lower
                var negative = false
                if index < upper, bytes[index] == UInt8(ascii: "-") || bytes[index] == UInt8(ascii: "+") {
                    negative = bytes[index] == UInt8(ascii: "-")
                    index += 1
                }
                guard index < upper else { return nil }
                var value = 0
                while index < upper {
                    let byte = bytes[index]
                    guard byte >= UInt8(ascii: "0"), byte <= UInt8(ascii: "9") else { return nil }
                    let digit = Int(byte - UInt8(ascii: "0"))
                    let (scaled, overflowScaled) = value.multipliedReportingOverflow(by: 10)
                    let (sum, overflowSum) =
                        negative ? scaled.subtractingReportingOverflow(digit) : scaled.addingReportingOverflow(digit)
                    guard !overflowScaled, !overflowSum else { return nil }
                    value = sum
                    index += 1
                }
                return value
            }
        }
    }
#endif
