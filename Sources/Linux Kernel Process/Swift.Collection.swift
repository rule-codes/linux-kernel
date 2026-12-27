extension Swift::Collection where Element == UInt8, SubSequence == Self {

    package mutating func part(before separator: UInt8) -> Self {
        let part = prefix { $0 != separator }
        self = suffix(from: part.endIndex).dropFirst()
        return part
    }

    package mutating func field(before separator: UInt8 = UInt8(ascii: " ")) -> Self? {
        self = drop { $0 == separator }
        return isEmpty ? nil : part(before: separator)
    }
}

extension Swift::Collection where Element == UInt8 {

    package func isEqual(to text: StaticString) -> Bool {
        count == text.utf8CodeUnitCount && isPrefixed(by: text)
    }

    package func isPrefixed(by text: StaticString) -> Bool {
        text.withUTF8Buffer { unsafe self.starts(with: $0) }
    }
}
