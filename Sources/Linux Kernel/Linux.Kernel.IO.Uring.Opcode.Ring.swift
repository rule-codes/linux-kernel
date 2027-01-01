#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Opcode {
        @frozen public struct Ring {
        }

        public static var ring: Ring.Type { Ring.self }
    }

    extension Linux.Kernel.IO.Uring.Opcode.Ring {
        public static let msg = Linux.Kernel.IO.Uring.Opcode(rawValue: 40)

        public static let cmd = Linux.Kernel.IO.Uring.Opcode(rawValue: 46)

        public static let cmd128 = Linux.Kernel.IO.Uring.Opcode(rawValue: 64)
    }

    extension Linux.Kernel.IO.Uring.Opcode.Ring: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Opcode.Ring: Swift.Hashable {}
#endif
