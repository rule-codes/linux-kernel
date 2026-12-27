#if os(Linux)
    internal import ISO_9945_Kernel_File
#endif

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

#if os(Linux)

    extension Linux.Process.Error {

        internal init(_ error: ISO.`9945`.Kernel.File.Open.Error) {
            switch error {
            case .path: self = .missing
            case .handle(let handle): self = .platform(Error::Error(code: handle.code))
            case .platform(let platform): self.init(code: platform.code)
            }
        }
    }

#endif
