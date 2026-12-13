public import Error

extension Linux.Kernel.Thread.Name {

    @frozen public enum Error: Swift::Error, Sendable, Equatable, Hashable {

        case length(Int)

        case terminator(at: Int)

        case platform(Error::Error.Code)
    }
}
