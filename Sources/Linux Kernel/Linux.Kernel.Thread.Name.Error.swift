public import Error

extension Linux.Kernel.Thread.Name {

    @frozen public enum Error: Swift::Error, Equatable, Hashable {

        case length(Int)

        case terminator(at: Int)

        case platform(Error::Error.Code)
    }
}
