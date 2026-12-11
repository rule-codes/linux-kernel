#if os(Linux)

    extension Linux.Kernel.File {

        @frozen public struct Sync: Sendable {}
    }

#endif
