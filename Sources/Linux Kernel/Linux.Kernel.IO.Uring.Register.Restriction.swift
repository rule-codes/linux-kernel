#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register {
        @frozen public struct Restriction {
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Restriction {
        public static let register = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 11)
    }

    extension Linux.Kernel.IO.Uring.Register.Opcode {
        public static var restriction: Linux.Kernel.IO.Uring.Register.Restriction.Type {
            Linux.Kernel.IO.Uring.Register.Restriction.self
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Restriction: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Register.Restriction: Swift.Hashable {}
#endif
