extension Linux.Thread.Stack {

    /// How much stack the threads of a process used: the answer to "how deep did the stacks go".
    public struct Use: Sendable, Hashable {

        /// The number of thread stacks. The main thread's stack is not one of them.
        public var count: Cardinal

        /// The common size of the stacks, in bytes, without their guards.
        public var size: Cardinal

        /// The most bytes any one stack used since its memory was mapped.
        public var peak: Cardinal

        public init(count: Cardinal, size: Cardinal, peak: Cardinal) {
            self.count = count
            self.size = size
            self.peak = peak
        }
    }
}

#if os(Linux)

    public import ISO_9945_Kernel_System

    extension Linux.Thread.Stack.Use {

        /// Measures the thread stacks of the process from `/proc/<pid>/maps`, `/proc/<pid>/pagemap`
        /// and `/proc/<pid>/mem`.
        ///
        /// A stack grows down and its untouched pages read as zero, so the used part of a stack
        /// runs from its first non-zero byte to the top of its memory. A stack that a thread
        /// used before (the C library keeps the stacks of ended threads for new ones) shows the
        /// deepest use of all its threads. The process keeps running while it is read: a stack
        /// that is unmapped between the reads counts in `count` and adds nothing to `peak`.
        ///
        /// - Throws: `.denied` when the caller may not read the process (it needs the same user and
        ///   a ptrace scope that allows it, or root), `.missing` when there is no such process.
        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
            let layout = try Linux.Thread.Stack.Layout(of: process)
            let memory = try Linux.Process.Memory(of: process)
            let page = Memory.Page.size.underlying.rawValue

            let buffer = UnsafeMutableRawBufferPointer.allocate(byteCount: 1 << 18, alignment: 8)
            defer { unsafe buffer.deallocate() }

            var peak: UInt = 0
            for mapping in layout.mappings {
                let used = try unsafe Linux.Thread.Stack.used(
                    of: mapping.range,
                    through: memory,
                    page: page,
                    buffer: buffer
                )
                peak = max(peak, used)
            }
            self.init(count: Cardinal(UInt(layout.mappings.count)), size: layout.size, peak: Cardinal(peak))
        }
    }

    extension Linux.Thread.Stack {

        /// The bytes from the first non-zero byte of `range` to its top, read through `memory`.
        ///
        /// A page that cannot be read (a guard, or memory unmapped since) counts as untouched.
        internal static func used(
            of range: Range<UInt>,
            through memory: borrowing Linux.Process.Memory,
            page: UInt,
            buffer: UnsafeMutableRawBufferPointer
        ) throws(Linux.Process.Error) -> UInt {
            var address = range.lowerBound
            let top = range.upperBound
            while address < top {
                let wanted = Int(min(UInt(buffer.count), top - address))
                let count = Int(
                    clamping: try unsafe memory.read(
                        at: address,
                        into: UnsafeMutableRawBufferPointer(rebasing: buffer[..<wanted])
                    )
                )
                guard count > 0 else {
                    address = (address / page + 1) * page
                    continue
                }
                if let index = unsafe firstNonZero(UnsafeRawBufferPointer(rebasing: buffer[..<count])) {
                    return top - (address + UInt(index))
                }
                address += UInt(count)
            }
            return 0
        }

        /// The index of the first byte of `bytes` that is not zero.
        internal static func firstNonZero(_ bytes: UnsafeRawBufferPointer) -> Int? {
            var index = 0
            let words = bytes.count & ~7
            while index < words {
                if unsafe bytes.loadUnaligned(fromByteOffset: index, as: UInt64.self) != 0 { break }
                index += 8
            }
            while index < bytes.count {
                if unsafe bytes[index] != 0 { return index }
                index += 1
            }
            return nil
        }
    }

#endif
