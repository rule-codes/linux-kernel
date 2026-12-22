public import Path

extension Linux.Process {

    @frozen public struct Mapping: Sendable, Hashable {

        public var range: Range<UInt>

        public var permissions: Permissions

        public var offset: UInt64

        public var device: Device

        public var inode: ISO.`9945`.Kernel.Inode

        public var backing: Backing?

        public init(
            range: Range<UInt>,
            permissions: Permissions,
            offset: UInt64 = 0,
            device: Device = Device(major: 0, minor: 0),
            inode: ISO.`9945`.Kernel.Inode = 0,
            backing: Backing? = nil
        ) {
            self.range = range
            self.permissions = permissions
            self.offset = offset
            self.device = device
            self.inode = inode
            self.backing = backing
        }
    }
}

extension Linux.Process.Mapping {

    public var size: Cardinal { Cardinal(range.upperBound - range.lowerBound) }

    public var isAnonymous: Bool {
        guard let backing else { return true }
        if case .region(.anonymous) = backing { return true }
        return false
    }
}

extension Linux.Process.Mapping {

    public init?(_ line: some StringProtocol) {
        self.init(utf8: line.utf8)
    }

    package init?(utf8 line: some Swift.Collection<UInt8>) {
        var rest = line.dropFirst(0)
        guard var bounds = rest.field() else { return nil }
        let first = bounds.part(before: UInt8(ascii: "-"))
        guard
            let lower = UInt(digits: first, radix: 16),
            let upper = UInt(digits: bounds, radix: 16),
            lower <= upper,
            let permissions = rest.field().flatMap({ Permissions(utf8: $0) }),
            let offset = rest.field().flatMap({ UInt64(digits: $0, radix: 16) }),
            let device = rest.field().flatMap({ Device(utf8: $0) }),
            let inode = rest.field().flatMap({ UInt64(digits: $0) })
        else { return nil }

        var backing: Backing? = nil
        let name = rest.drop { $0 == UInt8(ascii: " ") }
        if !name.isEmpty {
            guard let parsed = Backing(utf8: name) else { return nil }
            backing = parsed
        }

        self.init(
            range: lower..<upper,
            permissions: permissions,
            offset: offset,
            device: device,
            inode: ISO.`9945`.Kernel.Inode(inode),
            backing: backing
        )
    }
}
