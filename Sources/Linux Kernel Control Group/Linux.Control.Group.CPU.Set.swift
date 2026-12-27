extension Linux.Control.Group.CPU {

    @frozen public struct Set: Hashable {
        public var processors: Swift::Set<CPU::CPU.Logical.ID>

        public init(processors: Swift::Set<CPU::CPU.Logical.ID> = []) {
            self.processors = processors
        }
    }
}

extension Linux.Control.Group.CPU.Set {

    internal static var highest: UInt { 65_535 }

    public init(parsing text: some StringProtocol) throws(Linux.Process.Error) {
        var processors = Swift::Set<CPU::CPU.Logical.ID>()
        var rest = text.trimmingWhitespace.utf8.dropFirst(0)
        while !rest.isEmpty {
            var bounds = rest.part(before: UInt8(ascii: ","))
            if bounds.isEmpty { continue }
            let isRange = bounds.contains(UInt8(ascii: "-"))
            let lower = bounds.part(before: UInt8(ascii: "-"))
            guard let first = UInt(digits: lower), let last = UInt(digits: isRange ? bounds : lower), first <= last,
                last <= Self.highest
            else {
                throw .malformed(line: 1)
            }
            for processor in first...last {
                processors.insert(CPU::CPU.Logical.ID(_unchecked: Ordinal(processor)))
            }
        }
        self.init(processors: processors)
    }
}

#if os(Linux)

    extension Linux.Control.Group.CPU.Set {

        public init?(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
            try self.init(in: try Linux.Control.Group.Hierarchy(of: process, controller: "cpuset"))
        }

        internal init?(in hierarchy: Linux.Control.Group.Hierarchy?) throws(Linux.Process.Error) {
            guard let hierarchy else { return nil }
            let file = hierarchy.isUnified ? "/cpuset.cpus.effective" : "/cpuset.effective_cpus"
            for directory in hierarchy.directories {
                guard let text = try Linux.Control.Group.text(at: directory, suffix: file) else { continue }
                try self.init(parsing: text)
                return
            }
            return nil
        }
    }

#endif
