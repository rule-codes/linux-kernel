extension Linux.Kernel.File.Clone.Error {

    @frozen public enum Operation: Swift::String, Sendable, Equatable {

        case statfs

        case stat

        case ficlone

        case copyFileRange
    }
}
