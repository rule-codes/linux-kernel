#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register {
        @frozen public struct NAPI {
        }
    }

    extension Linux.Kernel.IO.Uring.Register.NAPI {
        public static let register = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 27)

        public static let unregister = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 28)
    }

    extension Linux.Kernel.IO.Uring.Register.Opcode {
        public static var napi: Linux.Kernel.IO.Uring.Register.NAPI.Type {
            Linux.Kernel.IO.Uring.Register.NAPI.self
        }
    }

    extension Linux.Kernel.IO.Uring.Register.NAPI: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Register.NAPI: Swift.Hashable {}
#endif
