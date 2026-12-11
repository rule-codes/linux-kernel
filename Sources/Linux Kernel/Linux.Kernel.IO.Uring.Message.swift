#if os(Linux)

    extension Linux.Kernel.IO.Uring {

        @frozen public struct Message: Sendable {}
    }

#endif
