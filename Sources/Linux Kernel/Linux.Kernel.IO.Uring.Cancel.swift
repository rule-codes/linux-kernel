#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring {
        @frozen public struct Cancel {
        }
    }

    extension Linux.Kernel.IO.Uring.Cancel {
        public static let async = Linux.Kernel.IO.Uring.Opcode(rawValue: 14)
    }

    extension Linux.Kernel.IO.Uring.Opcode {
        public static var cancel: Linux.Kernel.IO.Uring.Cancel.Type {
            Linux.Kernel.IO.Uring.Cancel.self
        }
    }

    extension Linux.Kernel.IO.Uring.Cancel: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Cancel: Swift.Hashable {}
#endif
