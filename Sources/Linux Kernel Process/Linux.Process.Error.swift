extension Linux.Process {

    @frozen public enum Error: Swift::Error, Sendable, Hashable {

        case denied

        case missing

        case malformed(line: Int)

        case platform(Error::Error)
    }
}

extension Linux.Process.Error: CustomStringConvertible {

    public var description: String {
        switch self {
        case .denied: "not permitted to read the process"
        case .missing: "no such process"
        case .malformed(let line): "line \(line) of the maps text is not a mapping"
        case .platform(let error): "\(error)"
        }
    }
}

extension Linux.Process.Error {

    package init(code: Error::Error.Code) {
        self =
            if code == .EACCES || code == .EPERM {
                .denied
            } else if code == .ENOENT {
                .missing
            } else {
                .platform(Error::Error(code: code))
            }
    }
}
