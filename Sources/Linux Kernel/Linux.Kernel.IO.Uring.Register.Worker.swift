#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register {
        @frozen public struct Worker {
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Worker {
        public static var affinity: Affinity.Type { Affinity.self }

        public static let max = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 19)
    }

    extension Linux.Kernel.IO.Uring.Register.Opcode {
        public static var worker: Linux.Kernel.IO.Uring.Register.Worker.Type {
            Linux.Kernel.IO.Uring.Register.Worker.self
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Worker: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Register.Worker: Swift.Hashable {}
#endif
