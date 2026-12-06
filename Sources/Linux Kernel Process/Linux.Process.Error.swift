extension Linux.Process {

    public enum Error: Swift::Error, Sendable, Hashable {

        /// The caller may not read this process: it needs the same user and a ptrace scope that allows it, or root.
        case denied

        /// There is no such process.
        case missing

        /// The line with this number (from 1) of the maps text is not a mapping as proc(5) describes one.
        case malformed(line: Int)

        /// Any other system error.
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

    /// The error for a system error code: `EACCES` and `EPERM` are `.denied`, `ENOENT` is `.missing`.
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
