#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring {
        @frozen public struct Futex {
        }
    }

    extension Linux.Kernel.IO.Uring.Futex {
        public static let wait = Linux.Kernel.IO.Uring.Opcode(rawValue: 51)

        public static let wake = Linux.Kernel.IO.Uring.Opcode(rawValue: 52)

        public static let waitv = Linux.Kernel.IO.Uring.Opcode(rawValue: 53)
    }

    extension Linux.Kernel.IO.Uring.Opcode {
        public static var futex: Linux.Kernel.IO.Uring.Futex.Type {
            Linux.Kernel.IO.Uring.Futex.self
        }
    }

    extension Linux.Kernel.IO.Uring.Futex: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Futex: Swift.Hashable {}
#endif
