#if os(Linux)

    import ISO_9945

    extension Linux.Kernel.IO.Uring.Buffer.Ring {

        @frozen public struct Count: Sendable, Equatable, Hashable {
            public let rawValue: UInt16

            @usableFromInline
            internal init(_unchecked rawValue: UInt16) {
                self.rawValue = rawValue
            }

            @inlinable
            public init?(_ value: UInt16) {
                guard value != 0, value & (value &- 1) == 0, value <= Self.maximum.rawValue else {
                    return nil
                }
                self.init(_unchecked: value)
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Buffer.Ring.Count {

        public static let maximum = Self(_unchecked: 1 << 15)

        @usableFromInline
        internal var mask: UInt16 { rawValue &- 1 }
    }

#endif
