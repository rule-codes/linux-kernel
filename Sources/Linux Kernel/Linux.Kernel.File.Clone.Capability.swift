extension Linux.Kernel.File.Clone {

    @frozen public enum Capability: Sendable, Equatable {

        case reflink

        case none
    }
}
