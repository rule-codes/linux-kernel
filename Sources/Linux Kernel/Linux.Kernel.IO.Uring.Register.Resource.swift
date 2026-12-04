#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register {
        public struct Resource {
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Resource {
        public static let sparse: UInt32 = 1
    }

#endif
