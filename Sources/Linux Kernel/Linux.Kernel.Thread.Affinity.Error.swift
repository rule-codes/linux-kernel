public import Error

extension Linux.Kernel.Thread.Affinity {

    @frozen public enum Error: Swift::Error, Sendable, Equatable, Hashable {

        case platform(Error::Error.Code)
    }
}
