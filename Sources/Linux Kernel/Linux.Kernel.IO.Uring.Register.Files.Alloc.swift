#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register.Files {
        @frozen public struct Alloc {
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Files.Alloc {
        public static let range = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 25)
    }

    extension Linux.Kernel.IO.Uring.Register.Files.Alloc: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Register.Files.Alloc: Swift.Hashable {}
#endif
