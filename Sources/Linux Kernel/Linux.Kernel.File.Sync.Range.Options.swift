#if os(Linux)

    internal import ISO_9945_C_Library
    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.File.Sync.Range {

        @frozen public struct Options: OptionSet {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.File.Sync.Range.Options {

        public static let waitBefore = Self(rawValue: UInt32(truncatingIfNeeded: SYNC_FILE_RANGE_WAIT_BEFORE))

        public static let write = Self(rawValue: UInt32(truncatingIfNeeded: SYNC_FILE_RANGE_WRITE))

        public static let waitAfter = Self(rawValue: UInt32(truncatingIfNeeded: SYNC_FILE_RANGE_WAIT_AFTER))
    }

    extension Linux.Kernel.File.Sync.Range.Options: Swift.Hashable {}
#endif
