#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring {
        @frozen public struct Poll {
        }
    }

    extension Linux.Kernel.IO.Uring.Poll {
        public static let add = Linux.Kernel.IO.Uring.Opcode(rawValue: 6)

        public static let remove = Linux.Kernel.IO.Uring.Opcode(rawValue: 7)
    }

    extension Linux.Kernel.IO.Uring.Opcode {
        public static var poll: Linux.Kernel.IO.Uring.Poll.Type {
            Linux.Kernel.IO.Uring.Poll.self
        }
    }

    extension Linux.Kernel.IO.Uring.Poll: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Poll: Swift.Hashable {}
#endif
