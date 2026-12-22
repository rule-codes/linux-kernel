#if os(Linux)

    import ISO_9945
    import Error
    import Memory
    import Path

    internal import ISO_9945_C_Library

    extension Linux.Kernel.Descriptor.Duplicate {
        @frozen public struct Options: OptionSet, Sendable, Equatable, Hashable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.Descriptor.Duplicate.Options {
        public static let closeOnExec = Self(rawValue: O_CLOEXEC)
    }

#endif
