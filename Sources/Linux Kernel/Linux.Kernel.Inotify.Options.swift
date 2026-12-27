#if os(Linux)

    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.Inotify {

        @frozen public struct Options: OptionSet, Hashable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.Inotify.Options {

        public static let cloexec = Self(rawValue: Int32(truncatingIfNeeded: IN_CLOEXEC))

        public static let nonblock = Self(rawValue: Int32(truncatingIfNeeded: IN_NONBLOCK))
    }

    extension Int32 {

        public init(_ options: Linux.Kernel.Inotify.Options) {
            self = options.rawValue
        }
    }

#endif
