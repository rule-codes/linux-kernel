#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register {
        @frozen public struct Resource {
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Resource {
        public static let sparse: UInt32 = 1
    }

    extension Linux.Kernel.IO.Uring.Register.Resource: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Register.Resource: Swift.Hashable {}
#endif
