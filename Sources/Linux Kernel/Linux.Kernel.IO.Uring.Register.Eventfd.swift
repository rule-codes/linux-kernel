#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register {
        @frozen public struct Eventfd {
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Eventfd {
        public static let register = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 4)

        public static let unregister = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 5)

        public static let async = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 7)
    }

    extension Linux.Kernel.IO.Uring.Register.Opcode {
        public static var eventfd: Linux.Kernel.IO.Uring.Register.Eventfd.Type {
            Linux.Kernel.IO.Uring.Register.Eventfd.self
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Eventfd: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Register.Eventfd: Swift.Hashable {}
#endif
