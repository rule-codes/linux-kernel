extension Linux.Process {

    @frozen public struct Mapping: Sendable, Hashable {

        public var range: Range<UInt>

        public var permissions: Permissions

        public var offset: UInt64

        public var device: Device

        public var inode: ISO.`9945`.Kernel.Inode

        // swift-linter:disable:next raw concept
        // REASON: proc(5)'s pathname field as the kernel wrote it: a pseudo-path such as [heap] or [anon:name], or a file name with " (deleted)" after it, which no file has; File.Path would claim a file that may not exist.
        public var path: String?

        public init(
            range: Range<UInt>,
            permissions: Permissions,
            offset: UInt64 = 0,
            device: Device = Device(major: 0, minor: 0),
            inode: ISO.`9945`.Kernel.Inode = 0,
            // swift-linter:disable:next raw concept
            // REASON: proc(5)'s pathname field, as the stored property above.
            path: String? = nil
        ) {
            self.range = range
            self.permissions = permissions
            self.offset = offset
            self.device = device
            self.inode = inode
            self.path = path
        }
    }
}

extension Linux.Process.Mapping {

    public var size: Cardinal { Cardinal(range.upperBound - range.lowerBound) }

    public var isAnonymous: Bool {
        guard let path else { return true }
        return path.hasPrefix("[anon:")
    }
}

extension Linux.Process.Mapping {

    public init?(_ line: some StringProtocol) {
        let fields = line.split(separator: " ", maxSplits: 5, omittingEmptySubsequences: true)
        guard fields.count >= 5 else { return nil }

        let bounds = fields[0].split(separator: "-", omittingEmptySubsequences: false)
        guard
            bounds.count == 2,
            let lower = UInt(bounds[0], radix: 16),
            let upper = UInt(bounds[1], radix: 16),
            lower <= upper,
            let permissions = Permissions(fields[1]),
            let offset = UInt64(fields[2], radix: 16),
            let device = Device(fields[3]),
            let inode = UInt64(fields[4], radix: 10)
        else { return nil }

        var path: String? = nil
        if fields.count == 6 {
            let name = fields[5].drop { $0 == " " }
            if !name.isEmpty { path = String(name) }
        }

        self.init(
            range: lower..<upper,
            permissions: permissions,
            offset: offset,
            device: device,
            inode: ISO.`9945`.Kernel.Inode(inode),
            path: path
        )
    }
}
