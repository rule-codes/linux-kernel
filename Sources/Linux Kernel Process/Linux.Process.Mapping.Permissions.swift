extension Linux.Process.Mapping {

    @frozen public struct Permissions: Hashable {
        public var read: Bool
        public var write: Bool
        public var execute: Bool
        public var isShared: Bool

        public init(read: Bool, write: Bool, execute: Bool, isShared: Bool = false) {
            self.read = read
            self.write = write
            self.execute = execute
            self.isShared = isShared
        }
    }
}

extension Linux.Process.Mapping.Permissions {

    public var isNone: Bool { !read && !write && !execute }

    public init?(_ text: some StringProtocol) {
        self.init(utf8: text.utf8)
    }

    package init?(utf8 text: some Swift.Collection<UInt8>) {
        func flag(_ byte: UInt8, _ set: UInt8) -> Bool? {
            if byte == set { return true }
            if byte == UInt8(ascii: "-") { return false }
            return nil
        }

        var bytes = text.makeIterator()
        guard
            let first = bytes.next(), let second = bytes.next(),
            let third = bytes.next(), let fourth = bytes.next(),
            bytes.next() == nil,
            let read = flag(first, UInt8(ascii: "r")),
            let write = flag(second, UInt8(ascii: "w")),
            let execute = flag(third, UInt8(ascii: "x"))
        else { return nil }

        let isShared: Bool
        switch fourth {
        case UInt8(ascii: "s"): isShared = true
        case UInt8(ascii: "p"): isShared = false
        default: return nil
        }

        self.init(read: read, write: write, execute: execute, isShared: isShared)
    }
}

extension Linux.Process.Mapping.Permissions: CustomStringConvertible {

    public var description: String {
        "\(read ? "r" : "-")\(write ? "w" : "-")\(execute ? "x" : "-")\(isShared ? "s" : "p")"
    }
}
