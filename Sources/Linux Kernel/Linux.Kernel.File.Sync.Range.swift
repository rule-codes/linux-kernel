#if os(Linux)

    extension Linux.Kernel.File.Sync {

        @frozen public struct Range {}
    }

    extension Linux.Kernel.File.Sync.Range: Swift.Equatable {}
    extension Linux.Kernel.File.Sync.Range: Swift.Hashable {}
#endif
