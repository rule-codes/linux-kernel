extension Linux.Process.Mapping {

    /// The `perms` field: `r`, `w`, `x`, then `s` (shared) or `p` (private, copy on write).
    public struct Permissions: Sendable, Hashable {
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

    /// Whether the mapping can be neither read, written nor executed, as a guard is.
    public var isNone: Bool { !read && !write && !execute }

    /// Parses the four characters of the field, such as `rw-p`.
    public init?(_ text: some StringProtocol) {
        let bytes = Array(text.utf8)
        guard bytes.count == 4 else { return nil }

        func flag(_ byte: UInt8, _ set: Unicode.Scalar) -> Bool? {
            if byte == UInt8(ascii: set) { return true }
            if byte == UInt8(ascii: "-") { return false }
            return nil
        }

        guard
            let read = flag(bytes[0], "r"),
            let write = flag(bytes[1], "w"),
            let execute = flag(bytes[2], "x")
        else { return nil }

        let isShared: Bool
        switch bytes[3] {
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
