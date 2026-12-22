public import Error

extension Linux.Kernel.File.Clone.Error {

    @frozen public enum Syscall: Swift::Error {

        case platform(code: Error::Error.Code, operation: Operation)
    }
}
