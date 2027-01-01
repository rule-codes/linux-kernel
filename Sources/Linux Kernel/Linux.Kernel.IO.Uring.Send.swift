#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring {
        @frozen public struct Send {
        }
    }

    extension Linux.Kernel.IO.Uring.Send {
        public static let standard = Linux.Kernel.IO.Uring.Opcode(rawValue: 26)

        public static let message = Linux.Kernel.IO.Uring.Opcode(rawValue: 9)

        public static var zero: Zero.Type { Zero.self }
    }

    extension Linux.Kernel.IO.Uring.Opcode {
        public static var send: Linux.Kernel.IO.Uring.Send.Type {
            Linux.Kernel.IO.Uring.Send.self
        }
    }

    extension Linux.Kernel.IO.Uring.Send: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Send: Swift.Hashable {}
#endif
