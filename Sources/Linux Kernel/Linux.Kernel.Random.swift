#if os(Linux) || os(Android) || os(OpenBSD)
    public import Standard_Library_Extensions_Span
    public import Cardinal

    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif
    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel {

        public enum Random: Sendable {}
    }

    extension Linux.Kernel.Random {

        /// One `getrandom(2)` call.
        ///
        /// - Returns: The number of bytes written, which may be fewer than `span.count`.
        public static func getrandom(_ span: inout Span<UInt8>.Mutable) throws(Error) -> Cardinal {
            try span.withUnsafeMutableBytes {
                (buffer: UnsafeMutableRawBufferPointer) throws(Error) -> Cardinal in
                try unsafe getrandom(buffer)
            }
        }

        /// One `getrandom(2)` call.
        ///
        /// - Returns: The number of bytes written, which may be fewer than `buffer.count`.
        @unsafe
        public static func getrandom(_ buffer: UnsafeMutableRawBufferPointer) throws(Error) -> Cardinal {
            guard let base = buffer.baseAddress, buffer.count > 0 else { return .zero }
            let result = unsafe swift_getrandom(base, buffer.count, 0)
            guard result == -1 else { return Cardinal(UInt(result)) }
            switch errno {
            case EINTR: throw .interrupted
            case EAGAIN: throw .entropyNotReady
            case let code: throw .systemError(code)
            }
        }
    }

#endif
