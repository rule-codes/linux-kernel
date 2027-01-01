#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring {
        @frozen public struct Write {
        }
    }

    extension Linux.Kernel.IO.Uring.Write {
        public static let standard = Linux.Kernel.IO.Uring.Opcode(rawValue: 23)

        public static var vectored: Vectored.Type { Vectored.self }

        public static let fixed = Linux.Kernel.IO.Uring.Opcode(rawValue: 5)
    }

    extension Linux.Kernel.IO.Uring.Opcode {
        public static var write: Linux.Kernel.IO.Uring.Write.Type {
            Linux.Kernel.IO.Uring.Write.self
        }
    }

    extension Linux.Kernel.IO.Uring.Write: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Write: Swift.Hashable {}
#endif
