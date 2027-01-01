#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register.Worker {
        @frozen public struct Affinity {
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Worker.Affinity {
        public static let register = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 17)

        public static let unregister = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 18)
    }

    extension Linux.Kernel.IO.Uring.Register.Worker.Affinity: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Register.Worker.Affinity: Swift.Hashable {}
#endif
