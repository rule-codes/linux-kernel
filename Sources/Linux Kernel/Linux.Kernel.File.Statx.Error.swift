#if os(Linux)

    public import Error
    internal import ISO_9945_C_Library

    extension Linux.Kernel.File.Statx {

        @frozen public struct Error: Swift::Error, Equatable {
            public let code: Error::Error.Code

            public init(code: Error::Error.Code) {
                self.code = code
            }
        }
    }

    extension Linux.Kernel.File.Statx.Error {

        public static let notFound = Self(code: .posix(ENOENT))

        public static let notDirectory = Self(code: .posix(ENOTDIR))

        public static let permissionDenied = Self(code: .posix(EACCES))

        internal static func current() -> Self {
            Self(code: .posix(errno))
        }
    }

    extension Linux.Kernel.File.Statx.Error: Swift.Hashable {}
#endif
