public import Linux_Kernel

extension Linux.Kernel.File.Clone.Error {

    public enum Operation: Swift::String, Sendable, Equatable {

        case statfs

        case stat

        case ficlone

        case copyFileRange
    }
}
