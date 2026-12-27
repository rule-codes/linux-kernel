extension Linux.Thread.Stack {

    @frozen public struct Use: Hashable {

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
            var block = [UInt8](repeating: 0, count: 262_144)

            var peak: UInt = 0
            for mapping in layout.mappings {
                var span = block.mutableSpan
                let used = try span.withUnsafeMutableBytes { buffer throws(Linux.Process.Error) in
                    try unsafe Linux.Thread.Stack.used(of: mapping.range, buffer: buffer) {
                        address,
                        part throws(Linux.Process.Error) in
                        try unsafe memory.read(at: address, into: part)
                    }
                }
                peak = max(peak, used)
            }
            self.init(count: Cardinal(UInt(layout.mappings.count)), size: layout.size, peak: Cardinal(peak))
        }
    }

    extension Linux.Thread.Stack {

        internal static func used(
            of range: Range<UInt>,
            buffer: UnsafeMutableRawBufferPointer,
            read: (UInt, UnsafeMutableRawBufferPointer) throws(Linux.Process.Error) -> Cardinal
        ) throws(Linux.Process.Error) -> UInt {
            var address = range.lowerBound
            let top = range.upperBound
            while address < top {
                let part = unsafe UnsafeMutableRawBufferPointer(rebasing: buffer.prefix(Int(clamping: top &- address)))
                let count = Int(clamping: try unsafe read(address, part))
                if let index = unsafe firstNonZero(UnsafeRawBufferPointer(rebasing: part.prefix(count))) {
                    return top &- (address &+ UInt(index))
                }
                if count > 0 {
                    address &+= UInt(count)
                } else {
                    let last = address | 4095
                    guard last < top else { break }
                    address = last &+ 1
                }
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
