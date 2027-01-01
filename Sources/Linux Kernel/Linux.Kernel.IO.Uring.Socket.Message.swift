#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Socket {
        @frozen public struct Message {
        }
    }

    extension Linux.Kernel.IO.Uring.Socket.Message {
        public static let send = Linux.Kernel.IO.Uring.Opcode(rawValue: 9)

        public static let receive = Linux.Kernel.IO.Uring.Opcode(rawValue: 10)
    }

    extension Linux.Kernel.IO.Uring.Socket.Message: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Socket.Message: Swift.Hashable {}
#endif
