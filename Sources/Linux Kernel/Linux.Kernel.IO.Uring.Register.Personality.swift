#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register {
        @frozen public struct Personality {
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Personality {
        public static let register = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 9)

        public static let unregister = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 10)
    }

    extension Linux.Kernel.IO.Uring.Register.Opcode {
        public static var personality: Linux.Kernel.IO.Uring.Register.Personality.Type {
            Linux.Kernel.IO.Uring.Register.Personality.self
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Personality: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Register.Personality: Swift.Hashable {}
#endif
