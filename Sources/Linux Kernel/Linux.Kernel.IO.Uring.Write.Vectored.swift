#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Write {
        @frozen public struct Vectored {
        }
    }

    extension Linux.Kernel.IO.Uring.Write.Vectored {
        public static let standard = Linux.Kernel.IO.Uring.Opcode(rawValue: 2)

        public static let fixed = Linux.Kernel.IO.Uring.Opcode(rawValue: 61)
    }

    extension Linux.Kernel.IO.Uring.Write.Vectored: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Write.Vectored: Swift.Hashable {}
#endif
