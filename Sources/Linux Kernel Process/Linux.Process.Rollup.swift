#if os(Linux)
    public import ISO_9945_Kernel_File
#endif

extension Linux.Process {

    @frozen public struct Rollup: Hashable {
        public var resident: Cardinal

        public var anonymous: Cardinal

        public var huge: Cardinal

        public init(resident: Cardinal, anonymous: Cardinal, huge: Cardinal) {
            self.resident = resident
            self.anonymous = anonymous
            self.huge = huge
        }
    }
}

extension Linux.Process.Rollup {

    public init(parsing text: some StringProtocol) throws(Linux.Process.Error) {
        try self.init(utf8: text.utf8)
    }

    private init(utf8 text: some Swift.Collection<UInt8>) throws(Linux.Process.Error) {
        var resident: Cardinal?
        var anonymous: Cardinal?
        var huge: Cardinal?
        var rest = text.dropFirst(0)
        var number = 0
        while !rest.isEmpty {
            var line = rest.part(before: UInt8(ascii: "\n"))
            number += 1
            let key = line.part(before: UInt8(ascii: ":"))
            let isResident = key.isEqual(to: "Rss")
            let isAnonymous = key.isEqual(to: "Anonymous")
            guard isResident || isAnonymous || key.isEqual(to: "AnonHugePages") else { continue }
            line = line.drop { $0 == UInt8(ascii: "\t") || $0 == UInt8(ascii: " ") }
            guard let field = line.field(), let value = UInt(digits: field),
                let unit = line.field(), unit.isEqual(to: "kB"), line.field() == nil
            else { throw .malformed(line: number) }
            let (bytes, overflowed) = value.multipliedReportingOverflow(by: 1024)
            guard !overflowed else { throw .malformed(line: number) }
            if isResident {
                resident = Cardinal(bytes)
            } else if isAnonymous {
                anonymous = Cardinal(bytes)
            } else {
                huge = Cardinal(bytes)
            }
        }
        guard let resident, let anonymous, let huge else { throw .malformed(line: number + 1) }
        self.init(resident: resident, anonymous: anonymous, huge: huge)
    }
}

#if os(Linux)

    extension Linux.Process.Rollup {

        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
            let path = Linux.Process.path("/proc/", Swift::String(Int32(process)), "/smaps_rollup")
            self = try unsafe Linux.Process.read(at: path.view) { bytes throws(Linux.Process.Error) in
                try unsafe Self(utf8: bytes)
            }
        }
    }

#endif
