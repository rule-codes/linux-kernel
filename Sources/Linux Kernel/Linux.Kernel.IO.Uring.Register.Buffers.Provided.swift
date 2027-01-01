#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register.Buffers {
        @frozen public struct Provided {
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Buffers.Provided {
        public static let register = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 22)

        public static let unregister = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 23)

        public static let status = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 26)
    }

    extension Linux.Kernel.IO.Uring.Register.Buffers.Provided: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Register.Buffers.Provided: Swift.Hashable {}
#endif
