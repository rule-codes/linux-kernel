#if os(Linux)

    extension Linux.Kernel.File.Sync {

        @frozen public struct Range: Sendable {}
    }

#endif
