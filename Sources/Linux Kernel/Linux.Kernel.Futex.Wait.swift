#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.Futex {

        @frozen public struct Wait {}
    }

    extension Linux.Kernel.Futex.Wait: Swift.Equatable {}
    extension Linux.Kernel.Futex.Wait: Swift.Hashable {}
#endif
