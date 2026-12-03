public import Linux_Kernel

extension Linux.Kernel.File.Clone {

    public enum Capability: Sendable, Equatable {

        case reflink

        case none
    }
}
