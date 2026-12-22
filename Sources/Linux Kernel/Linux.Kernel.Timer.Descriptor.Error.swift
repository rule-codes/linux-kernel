#if os(Linux)

    public import Error

    extension Linux.Kernel.Timer.Descriptor {

        @frozen public enum Error: Swift::Error, Sendable, Equatable, Hashable {

            case create(Error::Error.Code)

            case set(Error::Error.Code)
        }
    }

    extension Linux.Kernel.Timer.Descriptor.Error: CustomStringConvertible {
        public var description: Swift::String {
            switch self {
            case .create(let code):
                return Swift::String("timer descriptor creation failed", code: code)

            case .set(let code):
                return Swift::String("timer descriptor arm failed", code: code)
            }
        }
    }

    extension Linux.Kernel.Timer.Descriptor.Error {

        public var code: Error::Error.Code {
            switch self {
            case .create(let code): return code
            case .set(let code): return code
            }
        }
    }

#endif
