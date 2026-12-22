#if os(Linux)
    public import ISO_9945_Kernel_File
#endif

extension Linux.Process {

    @frozen public struct Status: Sendable, Hashable {
        public var resident: Cardinal

        public var peak: Cardinal

        public var threads: Cardinal

        public init(resident: Cardinal, peak: Cardinal, threads: Cardinal) {
            self.resident = resident
            self.peak = peak
            self.threads = threads
        }
    }
}

extension Linux.Process.Status {

    public init(parsing text: some StringProtocol) throws(Linux.Process.Error) {
        try self.init(utf8: text.utf8)
    }

    private init(utf8 text: some Swift.Collection<UInt8>) throws(Linux.Process.Error) {
        var resident: Cardinal?
        var peak: Cardinal?
        var threads: Cardinal?
        var rest = text[...]
        var number = 0
        while !rest.isEmpty {
            var line = rest.part(before: UInt8(ascii: "\n"))
            number += 1
            let key = line.part(before: UInt8(ascii: ":"))
            let isThreads = key.isEqual(to: "Threads")
            let isResident = key.isEqual(to: "VmRSS")
            guard isThreads || isResident || key.isEqual(to: "VmHWM") else { continue }
            line = line.drop { $0 == UInt8(ascii: "\t") || $0 == UInt8(ascii: " ") }
            guard let field = line.field(), let value = UInt(digits: field) else { throw .malformed(line: number) }
            if isThreads {
                threads = Cardinal(value)
                continue
            }
            let (bytes, overflowed) = value.multipliedReportingOverflow(by: 1024)
            guard let unit = line.field(), unit.isEqual(to: "kB"), line.field() == nil, !overflowed else {
                throw .malformed(line: number)
            }
            if isResident { resident = Cardinal(bytes) } else { peak = Cardinal(bytes) }
        }
        guard let resident, let peak, let threads else { throw .malformed(line: number + 1) }
        self.init(resident: resident, peak: peak, threads: threads)
    }
}

#if os(Linux)

    extension Linux.Process.Status {

        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
            let path = Linux.Process.path("/proc/", Swift::String(Int32(process)), "/status")
            self = try unsafe Linux.Process.read(at: path.view) { bytes throws(Linux.Process.Error) in
                try unsafe Self(utf8: bytes)
            }
        }
    }

#endif
