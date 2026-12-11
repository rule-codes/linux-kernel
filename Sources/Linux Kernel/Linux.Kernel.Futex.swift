#if os(Linux)

    import ISO_9945
    import Error
    import Memory
    import Path

    extension Linux.Kernel {

        @frozen public struct Futex: Sendable {}
    }

#endif
