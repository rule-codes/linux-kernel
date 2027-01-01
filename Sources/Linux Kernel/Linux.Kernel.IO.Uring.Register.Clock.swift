#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register {
        @frozen public struct Clock {
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Clock {
        public static let register = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 29)
    }

    extension Linux.Kernel.IO.Uring.Register.Opcode {
        public static var clock: Linux.Kernel.IO.Uring.Register.Clock.Type {
            Linux.Kernel.IO.Uring.Register.Clock.self
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Clock: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Register.Clock: Swift.Hashable {}
#endif
