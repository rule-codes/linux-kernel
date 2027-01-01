#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register {
        @frozen public struct Cancel {
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Cancel {
        public static let synchronous = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 24)
    }

    extension Linux.Kernel.IO.Uring.Register.Opcode {
        public static var cancel: Linux.Kernel.IO.Uring.Register.Cancel.Type {
            Linux.Kernel.IO.Uring.Register.Cancel.self
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Cancel: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Register.Cancel: Swift.Hashable {}
#endif
