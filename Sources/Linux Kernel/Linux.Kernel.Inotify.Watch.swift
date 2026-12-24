#if os(Linux)

    extension Linux.Kernel.Inotify {

        @frozen public struct Watch: RawRepresentable, Hashable, Sendable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Int32 {

        public init(_ watch: Linux.Kernel.Inotify.Watch) {
            self = watch.rawValue
        }
    }

#endif
