#if os(Linux)

    extension Linux.Kernel.Pipe {

        @frozen public struct Splice: Sendable {}
    }

#endif
