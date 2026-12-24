#if os(Linux)

    extension Linux.Kernel.Inotify {

        @frozen public struct Cookie: RawRepresentable, Hashable, Sendable {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

#endif
