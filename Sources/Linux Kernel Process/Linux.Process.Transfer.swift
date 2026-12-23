#if os(Linux)
    public import ISO_9945_Kernel_File
#endif

extension Linux.Process {

    @frozen public struct Transfer: Hashable, Sendable {
        public var calls: Bytes

        public var storage: Bytes

        public init(calls: Bytes, storage: Bytes) {
            self.calls = calls
            self.storage = storage
        }
    }
}

extension Linux.Process.Transfer {

    public init(parsing text: some StringProtocol) throws(Linux.Process.Error) {
        try self.init(utf8: text.utf8)
    }

    private init(utf8 text: some Swift.Collection<UInt8>) throws(Linux.Process.Error) {
        var read: Cardinal?
        var written: Cardinal?
        var loaded: Cardinal?
        var stored: Cardinal?
        var rest = text.dropFirst(0)
        var number = 0
        while !rest.isEmpty {
            var line = rest.part(before: UInt8(ascii: "\n"))
            number += 1
            let key = line.part(before: UInt8(ascii: ":"))
            let isRead = key.isEqual(to: "rchar")
            let isWritten = key.isEqual(to: "wchar")
            let isLoaded = key.isEqual(to: "read_bytes")
            guard isRead || isWritten || isLoaded || key.isEqual(to: "write_bytes") else { continue }
            guard let field = line.field(), let value = UInt(digits: field), line.field() == nil else {
                throw .malformed(line: number)
            }
            let bytes = Cardinal(value)
            if isRead {
                read = bytes
            } else if isWritten {
                written = bytes
            } else if isLoaded {
                loaded = bytes
            } else {
                stored = bytes
            }
        }
        guard let read, let written, let loaded, let stored else { throw .malformed(line: number + 1) }
        self.init(
            calls: Bytes(read: read, written: written),
            storage: Bytes(read: loaded, written: stored)
        )
    }
}

#if os(Linux)

    extension Linux.Process.Transfer {

        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
            let path = Linux.Process.path("/proc/", Swift::String(Int32(process)), "/io")
            self = try unsafe Linux.Process.read(at: path.view) { bytes throws(Linux.Process.Error) in
                try unsafe Self(utf8: bytes)
            }
        }
    }

#endif
