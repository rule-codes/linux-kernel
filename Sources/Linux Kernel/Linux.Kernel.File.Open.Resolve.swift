#if os(Linux)

    import ISO_9945
    import ISO_9945_Kernel_File
    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.File.Open {

        @frozen public struct Resolve: OptionSet {
            public let rawValue: UInt64

            public init(rawValue: UInt64) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.File.Open.Resolve {

        public static let beneath = Self(rawValue: UInt64(truncatingIfNeeded: RESOLVE_BENEATH))

        public static let inRoot = Self(rawValue: UInt64(truncatingIfNeeded: RESOLVE_IN_ROOT))

        public static let noMagicLinks = Self(rawValue: UInt64(truncatingIfNeeded: RESOLVE_NO_MAGICLINKS))

        public static let noSymlinks = Self(rawValue: UInt64(truncatingIfNeeded: RESOLVE_NO_SYMLINKS))

        public static let noXdev = Self(rawValue: UInt64(truncatingIfNeeded: RESOLVE_NO_XDEV))

        public static let cached = Self(rawValue: UInt64(truncatingIfNeeded: RESOLVE_CACHED))
    }

    extension Linux.Kernel.File.Open.Resolve: Swift.Hashable {}
#endif
