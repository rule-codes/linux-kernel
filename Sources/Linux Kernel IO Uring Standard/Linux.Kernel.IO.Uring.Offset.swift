#if os(Linux)

    public import Linux_Standard_Core
    public import Linux_Kernel_IO_Standard
    public import ISO_9945_Core
    import ISO_9945_Kernel_File
    public import Space

    import Binary

    extension Linux.Kernel.IO.Uring {

        public typealias Offset = Space::Space.Coordinate.X<Space>.Value<UInt64>
    }

    extension Linux.Kernel.IO.Uring.Offset {

        public static let zero: Self = .init(UInt64(0))

        public static let current = Self(UInt64.max)
    }

    extension Linux.Kernel.IO.Uring.Offset {

        public init(_ fileOffset: ISO.`9945`.Kernel.File.Offset) {
            if fileOffset.underlying >= 0 {
                self.init(UInt64(fileOffset.underlying))
            } else {
                self = .current
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Offset {
        public var description: Swift::String {
            if self == .current {
                return "current"
            }
            return "\(underlying)"
        }
    }

#endif
