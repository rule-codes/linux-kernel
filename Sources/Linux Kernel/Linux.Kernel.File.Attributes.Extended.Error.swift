#if os(Linux)

    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_File
    import Path
    public import Error

    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.File.Attributes.Extended {

        @frozen public struct Error: Swift::Error {
            public let code: Error::Error.Code

            public init(code: Error::Error.Code) {
                self.code = code
            }
        }
    }

    extension Linux.Kernel.File.Attributes.Extended.Error {

        public static let notFound = Error(code: .posix(ENODATA))

        public static let noSpace = Error(code: .posix(ENOSPC))

        public static let permissionDenied = Error(code: .posix(EACCES))

        @usableFromInline
        internal static func current() -> Self {
            Self(code: .posix(errno))
        }
    }

    extension Linux.Kernel.File.Attributes.Extended.Error: Swift.Equatable {}
    extension Linux.Kernel.File.Attributes.Extended.Error: Swift.Hashable {}
#endif
