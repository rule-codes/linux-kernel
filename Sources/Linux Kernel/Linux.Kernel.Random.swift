#if os(Linux) || os(Android) || os(OpenBSD)
    public import Standard_Library_Extensions_Span
    public import Cardinal

    internal import ISO_9945_C_Library
    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel {

        public enum Random: Sendable {}
    }

    extension Linux.Kernel.Random {

        public static func getrandom(_ span: inout Span<UInt8>.Mutable) throws(Error) -> Cardinal {
            try span.withUnsafeMutableBytes {
                (buffer: UnsafeMutableRawBufferPointer) throws(Error) -> Cardinal in
                try unsafe getrandom(buffer)
            }
        }

        @unsafe
        public static func getrandom(_ buffer: UnsafeMutableRawBufferPointer) throws(Error) -> Cardinal {
            let result = unsafe swift_getrandom(buffer.baseAddress, buffer.count, 0)
            guard result >= 0 else { throw Error(errno) }
            return Cardinal(UInt(bitPattern: result))
        }
    }

#endif
