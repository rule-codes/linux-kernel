#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring {
        @frozen public struct Memory {
        }
    }

    extension Linux.Kernel.IO.Uring.Memory {
        public static let madvise = Linux.Kernel.IO.Uring.Opcode(rawValue: 25)
    }

    extension Linux.Kernel.IO.Uring.Opcode {
        public static var memory: Linux.Kernel.IO.Uring.Memory.Type {
            Linux.Kernel.IO.Uring.Memory.self
        }
    }

    extension Linux.Kernel.IO.Uring.Memory: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Memory: Swift.Hashable {}
#endif
