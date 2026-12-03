public import Error
public import Linux_Kernel

extension Linux.Kernel.Thread.Affinity {

    public enum Error: Swift::Error, Sendable, Equatable, Hashable {

        case platform(Error::Error.Code)
    }
}
