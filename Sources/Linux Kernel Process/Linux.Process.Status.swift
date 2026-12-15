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
        var resident: Cardinal?
        var peak: Cardinal?
        var threads: Cardinal?
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
        for (offset, line) in lines.enumerated() {
            guard let colon = line.firstIndex(of: ":") else { continue }
            let key = line[..<colon]
            guard key == "VmRSS" || key == "VmHWM" || key == "Threads" else { continue }
            let fields = line[line.index(after: colon)...].split(whereSeparator: \.isWhitespace)
            guard let first = fields.first, let number = UInt(first) else { throw .malformed(line: offset + 1) }
            switch key {
            case "Threads":
                threads = Cardinal(number)

            default:
                guard fields.count == 2, fields[1] == "kB" else { throw .malformed(line: offset + 1) }
                let (bytes, overflowed) = number.multipliedReportingOverflow(by: 1024)
                guard !overflowed else { throw .malformed(line: offset + 1) }
                if key == "VmRSS" { resident = Cardinal(bytes) } else { peak = Cardinal(bytes) }
            }
        }
        guard let resident, let peak, let threads else { throw .malformed(line: lines.count) }
        self.init(resident: resident, peak: peak, threads: threads)
    }
}

#if os(Linux)

    extension Linux.Process.Status {

        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
            try self.init(parsing: try Linux.Process.text(at: "/proc/\(process.rawValue)/status"))
        }
    }

#endif
