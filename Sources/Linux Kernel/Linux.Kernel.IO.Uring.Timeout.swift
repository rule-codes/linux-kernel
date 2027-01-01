#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring {
        @frozen public struct Timeout {
        }
    }

    extension Linux.Kernel.IO.Uring.Timeout {
        public static let standard = Linux.Kernel.IO.Uring.Opcode(rawValue: 11)

        public static let remove = Linux.Kernel.IO.Uring.Opcode(rawValue: 12)

        public static let link = Linux.Kernel.IO.Uring.Opcode(rawValue: 15)
    }

    extension Linux.Kernel.IO.Uring.Opcode {
        public static var timeout: Linux.Kernel.IO.Uring.Timeout.Type {
            Linux.Kernel.IO.Uring.Timeout.self
        }
    }

    extension Linux.Kernel.IO.Uring.Timeout: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Timeout: Swift.Hashable {}
#endif
