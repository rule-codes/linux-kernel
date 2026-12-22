extension Linux.Process {

    @frozen public enum Error: Swift::Error, Hashable {

        case forbidden

        case missing

        case malformed(line: Int)

        case platform(Error::Error)
    }
}

extension Linux.Process.Error: CustomStringConvertible {

    public var description: String {
        switch self {
        case .forbidden: "not permitted to read the process"
        case .missing: "no such process"
        case .malformed(let line): "line \(line) of the text is malformed"
        case .platform(let error): "\(error)"
        }
    }
}

extension Linux.Process.Error {

    package init(code: Error::Error.Code) {
        self =
            switch code {
            case .EACCES, .EPERM: .forbidden
            case .ENOENT: .missing
            default: .platform(Error::Error(code: code))
            }
    }
}
