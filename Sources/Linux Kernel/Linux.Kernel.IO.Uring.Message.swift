#if os(Linux)

    extension Linux.Kernel.IO.Uring {

        @frozen public struct Message {}
    }

    extension Linux.Kernel.IO.Uring.Message: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Message: Swift.Hashable {}
#endif
