extension Linux.Kernel.File.Clone {

    @frozen public enum Capability: Equatable {

        case reflink

        case none
    }
}
