#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register {
        @frozen public struct Files {
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Files {
        public static let register = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 2)

        public static let unregister = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 3)

        public static let update = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 6)

        public static let register2 = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 13)

        public static let update2 = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 14)

        public static var alloc: Alloc.Type { Alloc.self }

        public static let skip: Int32 = -2

        public static let indexAlloc: UInt32 = 0xFFFF_FFFF
    }

    extension Linux.Kernel.IO.Uring.Register.Opcode {
        public static var files: Linux.Kernel.IO.Uring.Register.Files.Type {
            Linux.Kernel.IO.Uring.Register.Files.self
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Files: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Register.Files: Swift.Hashable {}
#endif
