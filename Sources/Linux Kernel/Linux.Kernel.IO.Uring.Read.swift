#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring {
        @frozen public struct Read {
        }
    }

    extension Linux.Kernel.IO.Uring.Read {
        public static let standard = Linux.Kernel.IO.Uring.Opcode(rawValue: 22)

        public static var vectored: Vectored.Type { Vectored.self }

        public static let fixed = Linux.Kernel.IO.Uring.Opcode(rawValue: 4)

        public static let multishot = Linux.Kernel.IO.Uring.Opcode(rawValue: 49)
    }

    extension Linux.Kernel.IO.Uring.Opcode {
        public static var read: Linux.Kernel.IO.Uring.Read.Type {
            Linux.Kernel.IO.Uring.Read.self
        }
    }

    extension Linux.Kernel.IO.Uring.Read: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Read: Swift.Hashable {}
#endif
