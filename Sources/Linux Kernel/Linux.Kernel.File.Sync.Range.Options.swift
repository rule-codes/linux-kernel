#if os(Linux)

    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif
    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.File.Sync.Range {

        @frozen public struct Options: OptionSet, Sendable {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.File.Sync.Range.Options {

        public static let waitBefore = Self(rawValue: UInt32(SYNC_FILE_RANGE_WAIT_BEFORE))

        public static let write = Self(rawValue: UInt32(SYNC_FILE_RANGE_WRITE))

        public static let waitAfter = Self(rawValue: UInt32(SYNC_FILE_RANGE_WAIT_AFTER))
    }

#endif
