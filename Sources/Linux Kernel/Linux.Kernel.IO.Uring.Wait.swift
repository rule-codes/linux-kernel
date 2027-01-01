#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring {
        @frozen public struct Wait {
        }
    }

    extension Linux.Kernel.IO.Uring.Wait {
        public static let id = Linux.Kernel.IO.Uring.Opcode(rawValue: 50)
    }

    extension Linux.Kernel.IO.Uring.Opcode {
        public static var wait: Linux.Kernel.IO.Uring.Wait.Type {
            Linux.Kernel.IO.Uring.Wait.self
        }
    }

    extension Linux.Kernel.IO.Uring.Wait: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Wait: Swift.Hashable {}
#endif
