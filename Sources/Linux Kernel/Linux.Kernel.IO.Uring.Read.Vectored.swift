#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Read {
        @frozen public struct Vectored {
        }
    }

    extension Linux.Kernel.IO.Uring.Read.Vectored {
        public static let standard = Linux.Kernel.IO.Uring.Opcode(rawValue: 1)

        public static let fixed = Linux.Kernel.IO.Uring.Opcode(rawValue: 60)
    }

    extension Linux.Kernel.IO.Uring.Read.Vectored: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Read.Vectored: Swift.Hashable {}
#endif
