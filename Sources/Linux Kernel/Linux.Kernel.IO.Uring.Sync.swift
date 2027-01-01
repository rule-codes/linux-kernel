#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring {
        @frozen public struct Sync {
        }
    }

    extension Linux.Kernel.IO.Uring.Sync {
        public static var file: File.Type { File.self }
    }

    extension Linux.Kernel.IO.Uring.Opcode {
        public static var sync: Linux.Kernel.IO.Uring.Sync.Type {
            Linux.Kernel.IO.Uring.Sync.self
        }
    }

    extension Linux.Kernel.IO.Uring.Sync: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Sync: Swift.Hashable {}
#endif
