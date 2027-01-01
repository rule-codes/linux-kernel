#if os(Linux)

    extension Linux.Kernel.IO.Uring.Fixed {

        @frozen public struct Install {}
    }

    extension Linux.Kernel.IO.Uring.Fixed.Install: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Fixed.Install: Swift.Hashable {}
#endif
