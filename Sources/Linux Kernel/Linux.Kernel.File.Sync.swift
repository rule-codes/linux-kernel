#if os(Linux)

    extension Linux.Kernel.File {

        @frozen public struct Sync {}
    }

    extension Linux.Kernel.File.Sync: Swift.Equatable {}
    extension Linux.Kernel.File.Sync: Swift.Hashable {}
#endif
