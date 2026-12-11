extension Linux.Thread.Stack {

    @frozen public struct Use: Sendable, Hashable {

        public var count: Cardinal

        public var size: Cardinal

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
