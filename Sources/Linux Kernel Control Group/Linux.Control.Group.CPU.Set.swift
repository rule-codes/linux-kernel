extension Linux.Control.Group.CPU {

    @frozen public struct Set: Sendable, Hashable {
        public var processors: Swift::Set<CPU::CPU.Logical.ID>

        public init(processors: Swift::Set<CPU::CPU.Logical.ID> = []) {
            self.processors = processors
        }
    }
}

extension Linux.Control.Group.CPU.Set {

    public init(parsing text: some StringProtocol) throws(Linux.Process.Error) {
        var processors = Swift::Set<CPU::CPU.Logical.ID>()
        for part in text.trimmingWhitespace.split(separator: ",") {
            let bounds = part.split(separator: "-", omittingEmptySubsequences: false)
            guard bounds.count <= 2, let lower = bounds.first, let upper = bounds.last,
                let first = UInt(lower), let last = UInt(upper), first <= last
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
            guard let hierarchy = try Linux.Control.Group.Hierarchy(of: process, controller: "cpuset") else {
                return nil
            }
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
