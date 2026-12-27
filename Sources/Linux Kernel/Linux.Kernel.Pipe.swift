extension Linux.Kernel {

    public enum Pipe: Sendable {}
}

#if os(Linux)

    @_spi(Syscall) public import ISO_9945
    import Error
    public import Pair

    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.Pipe {
        internal static func pipe2(
            flags: Options
        ) throws(ISO.`9945`.Kernel.Pipe.Error) -> (read: Int32, write: Int32) {
            var ends = InlineArray<2, Int32>(repeating: -1)
            var span = ends.mutableSpan
            guard span.withUnsafeMutableBufferPointer({ unsafe swift_pipe2($0.baseAddress, .init(flags)) }) == 0 else {
                throw .platform(Error::Error(code: .posix(errno)))
            }

            return (read: ends[0], write: ends[1])
        }

        public static func pipe2(
            flags: Options
        ) throws(ISO.`9945`.Kernel.Pipe.Error) -> Pair<ISO.`9945`.Kernel.Descriptor, ISO.`9945`.Kernel.Descriptor> {
            let raw = try pipe2(flags: flags) as (read: Int32, write: Int32)
            return Pair(
                ISO.`9945`.Kernel.Descriptor(_rawValue: raw.read),
                ISO.`9945`.Kernel.Descriptor(_rawValue: raw.write)
            )
        }
    }

#endif
