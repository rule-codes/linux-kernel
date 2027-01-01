#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Sync {
        @frozen public struct File {
        }
    }

    extension Linux.Kernel.IO.Uring.Sync.File {
        public static let standard = Linux.Kernel.IO.Uring.Opcode(rawValue: 3)

        public static let range = Linux.Kernel.IO.Uring.Opcode(rawValue: 8)
    }

    extension Linux.Kernel.IO.Uring.Sync.File: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Sync.File: Swift.Hashable {}
#endif
