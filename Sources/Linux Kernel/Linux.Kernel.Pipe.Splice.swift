#if os(Linux)

    extension Linux.Kernel.Pipe {

        @frozen public struct Splice {}
    }

    extension Linux.Kernel.Pipe.Splice: Swift.Equatable {}
    extension Linux.Kernel.Pipe.Splice: Swift.Hashable {}
#endif
