#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring {
        @frozen public struct Epoll {
        }
    }

    extension Linux.Kernel.IO.Uring.Epoll {
        public static let ctl = Linux.Kernel.IO.Uring.Opcode(rawValue: 29)

        public static let wait = Linux.Kernel.IO.Uring.Opcode(rawValue: 59)
    }

    extension Linux.Kernel.IO.Uring.Opcode {
        public static var epoll: Linux.Kernel.IO.Uring.Epoll.Type {
            Linux.Kernel.IO.Uring.Epoll.self
        }
    }

    extension Linux.Kernel.IO.Uring.Epoll: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Epoll: Swift.Hashable {}
#endif
