#if os(Linux)

    public import ISO_9945_Kernel_File
    @_spi(Syscall) import ISO_9945
    internal import Linux_Kernel_Shims

    extension Linux.Process {

        @frozen public struct Descriptors: Hashable {
            public let count: Cardinal
        }
    }

    extension Linux.Process.Descriptors {

        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
            try self.init(in: try Self.directory(of: process))
        }

        internal init(in directory: borrowing ISO.`9945`.Kernel.Descriptor) throws(Linux.Process.Error) {
            var storage = InlineArray<512, UInt64>(repeating: 0)
            var span = storage.mutableSpan
            var count: UInt = 0
            var isAtEnd = false
            while !isAtEnd {
                let entries = span.withUnsafeMutableBytes { buffer in
                    unsafe Self.entries(of: directory, into: buffer)
                }
                guard let entries else { throw .missing }
                count &+= entries
                isAtEnd = entries == 0
            }
            self.count = Cardinal(count).subtract.saturating(2)
        }

        private static func directory(
            of process: ISO.`9945`.Kernel.Process.ID
        ) throws(Linux.Process.Error) -> ISO.`9945`.Kernel.Descriptor {
            let path = Linux.Process.path("/proc/", Swift::String(Int32(process)), "/fd")
            do throws(Linux.Process.Error) {
                return try Linux.Process.open(path.view)
            } catch {
                throw .missing
            }
        }

        private static func entries(
            of directory: borrowing ISO.`9945`.Kernel.Descriptor,
            into buffer: UnsafeMutableRawBufferPointer
        ) -> UInt? {
            let read = unsafe swift_getdents64(directory._rawValue, buffer.baseAddress, buffer.count)
            guard read >= 0 else { return nil }
            var entries: UInt = 0
            var offset = 0
            while offset < read {
                offset &+= Int(unsafe buffer.loadUnaligned(fromByteOffset: offset &+ 16, as: UInt16.self))
                entries &+= 1
            }
            return entries
        }
    }

#endif
