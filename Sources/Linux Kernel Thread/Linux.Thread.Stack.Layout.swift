extension Linux.Thread.Stack {

    /// The thread stacks among the mappings of a process.
    ///
    /// A guard is a mapping with no permissions, or a run of guard pages inside a mapping
    /// (`madvise(MADV_GUARD_INSTALL)`, which glibc 2.42 and later use for thread stacks). A
    /// candidate is the anonymous, readable and writable memory that starts where a guard ends,
    /// up to the next guard or the end of its mapping. So consecutive stacks that the kernel
    /// merged into one mapping count one by one. The stacks are the candidates of the most
    /// common size; a candidate whose size differs from it by at most four pages counts with it.
    /// The main thread's stack (`[stack]`) is not a candidate: it has a name and no guard.
    public struct Layout: Sendable, Hashable {

        /// The most common size of a candidate, in bytes; zero when there is no candidate.
        public var size: Cardinal

        /// The stacks, in address order. Each one is the part of its mapping that the stack covers.
        public var mappings: [Linux.Process.Mapping]

        public init(size: Cardinal, mappings: [Linux.Process.Mapping]) {
            self.size = size
            self.mappings = mappings
        }
    }
}

extension Linux.Thread.Stack.Layout {

    /// The number of pages by which a stack's size may differ from the common size.
    internal static var tolerance: UInt { 4 }

    /// Finds the thread stacks in `map`.
    ///
    /// - Parameters:
    ///   - guards: The runs of guard pages inside mappings, which `map` does not show.
    ///   - page: The page size of the process.
    ///
    /// When two sizes gather the same number of candidates, the one more candidates have exactly
    /// wins, then the larger one.
    public init(
        _ map: Linux.Process.Map,
        guards: [Range<UInt>] = [],
        page: Memory.Page.Size
    ) {
        let candidates = Self.candidates(map, guards: guards)
        let slack = Self.tolerance * page.underlying.rawValue

        func length(_ mapping: Linux.Process.Mapping) -> UInt {
            mapping.range.upperBound - mapping.range.lowerBound
        }
        func near(_ mapping: Linux.Process.Mapping, _ size: UInt) -> Bool {
            let other = length(mapping)
            return (other > size ? other - size : size - other) <= slack
        }

        var exact: [UInt: Int] = [:]
        for candidate in candidates {
            exact[length(candidate), default: 0] += 1
        }

        var best: (size: UInt, near: Int, exact: Int)? = nil
        for (size, count) in exact {
            let entry = (size: size, near: candidates.count { near($0, size) }, exact: count)
            guard let current = best else {
                best = entry
                continue
            }
            if (entry.near, entry.exact, entry.size) > (current.near, current.exact, current.size) {
                best = entry
            }
        }

        guard let best else {
            self.init(size: .zero, mappings: [])
            return
        }
        self.init(size: Cardinal(best.size), mappings: candidates.filter { near($0, best.size) })
    }

    /// The memory after each guard, in address order.
    internal static func candidates(
        _ map: Linux.Process.Map,
        guards: [Range<UInt>]
    ) -> [Linux.Process.Mapping] {
        let bounds = (map.mappings.filter(\.permissions.isNone).map(\.range) + guards)
            .sorted { $0.lowerBound < $1.lowerBound }
        let memory = map.mappings.filter {
            $0.permissions.read && $0.permissions.write && $0.isAnonymous
        }

        var candidates: [Linux.Process.Mapping] = []
        candidates.reserveCapacity(bounds.count)
        var index = memory.startIndex
        for (position, bound) in bounds.enumerated() {
            let start = bound.upperBound
            while index < memory.endIndex, memory[index].range.upperBound <= start {
                index += 1
            }
            guard index < memory.endIndex, memory[index].range.lowerBound <= start else { continue }

            var end = memory[index].range.upperBound
            if let next = bounds.dropFirst(position + 1).first(where: { $0.lowerBound >= start }) {
                end = min(end, next.lowerBound)
            }
            guard start < end else { continue }

            var candidate = memory[index]
            candidate.range = start..<end
            candidates.append(candidate)
        }
        return candidates
    }
}

#if os(Linux)

    public import ISO_9945_Kernel_System

    extension Linux.Thread.Stack.Layout {

        /// Reads the mappings and guard pages of the process and finds its thread stacks.
        ///
        /// - Throws: `.denied` when the caller may not read the process (it needs the same user and
        ///   a ptrace scope that allows it, or root), `.missing` when there is no such process.
        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
            let map = try Linux.Process.Map(of: process)
            let page = Memory.Page.size
            let pagemap = try Linux.Process.Pagemap(of: process)

            let memory = map.mappings.filter {
                $0.permissions.read && $0.permissions.write && $0.isAnonymous
            }
            var guards: [Range<UInt>] = []
            guards.reserveCapacity(memory.count)
            for mapping in memory {
                try pagemap.guards(in: mapping.range, page: page.underlying.rawValue, into: &guards)
            }
            self.init(map, guards: guards, page: page)
        }
    }

#endif
