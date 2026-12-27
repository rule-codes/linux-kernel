#if os(Linux)
    public import String
#endif

extension Linux.Mount {

    public struct Table: Sendable, Hashable {
        public var mounts: [Linux.Mount]

        public init(_ mounts: [Linux.Mount] = []) {
            self.mounts = mounts
        }
    }
}

extension Linux.Mount.Table {

    public init(parsing text: some StringProtocol) throws(Linux.Process.Error) {
        try self.init(utf8: text.utf8)
    }

    private init(utf8 text: some Swift.Collection<UInt8>) throws(Linux.Process.Error) {
        var mounts: [Linux.Mount] = []
        var rest = text.dropFirst(0)
        var number = 0
        while !rest.isEmpty {
            let line = rest.part(before: UInt8(ascii: "\n"))
            number += 1
            if line.isEmpty { continue }
            guard let mount = Linux.Mount(utf8: line) else { throw .malformed(line: number) }
            if mounts.isEmpty { mounts.reserveCapacity(text.count { $0 == UInt8(ascii: "\n") } + 1) }
            mounts.append(mount)
        }
        self.init(mounts)
    }

    public subscript(id id: UInt64) -> Linux.Mount? {
        mounts.first { $0.id == id }
    }
}

#if os(Linux)

    extension Linux.Mount.Table {

        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
            let path = Linux.Process.path("/proc/", Swift::String(Int32(process)), "/mountinfo")
            self = try unsafe Linux.Process.read(at: path.view) { bytes throws(Linux.Process.Error) in
                try unsafe Self(utf8: bytes)
            }
        }

        public func mount(containing path: borrowing Path.Borrowed) throws(Linux.Kernel.File.Statx.Error) -> Linux.Mount? {
            self[try Linux.Kernel.File.Statx.get(path: path, mask: .mountId)]
        }

        public func mount(
            containing descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Linux.Kernel.File.Statx.Error) -> Linux.Mount? {
            self[try Linux.Kernel.File.Statx.get(descriptor, mask: .mountId)]
        }

        internal subscript(file: Linux.Kernel.File.Statx) -> Linux.Mount? {
            file.mask.contains(.mountId) ? self[id: file.mountId] : nil
        }
    }

#endif
