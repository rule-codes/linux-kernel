#if os(Linux)
    public import Error

    extension Linux.Kernel.Event.Descriptor {

        @frozen public enum Error: Swift::Error, Sendable, Equatable, Hashable {

            case create(Error::Error.Code)

            case read(Error::Error.Code)

            case write(Error::Error.Code)

            case wouldBlock
        }
    }

    extension Linux.Kernel.Event.Descriptor.Error: CustomStringConvertible {
        public var description: Swift::String {
            switch self {
            case .create(let code):
                return Swift::String("event descriptor creation failed", code: code)

            case .read(let code):
                return Swift::String("event descriptor read failed", code: code)

            case .write(let code):
                return Swift::String("event descriptor write failed", code: code)

            case .wouldBlock:
                return "operation would block"
            }
        }
    }

    extension Linux.Kernel.Event.Descriptor.Error {

        public var code: Error::Error.Code? {
            switch self {
            case .create(let code): return code
            case .read(let code): return code
            case .write(let code): return code
            case .wouldBlock: return nil
            }
        }
    }

#endif
