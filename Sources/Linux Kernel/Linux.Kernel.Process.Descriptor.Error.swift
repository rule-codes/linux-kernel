#if os(Linux)

    import ISO_9945
    import ISO_9945_Kernel_Process
    public import Error

    extension Linux.Kernel.Process.Descriptor {

        @frozen public enum Error: Swift::Error, Sendable, Equatable, Hashable {

            case create(Error::Error.Code)
        }
    }

    extension Linux.Kernel.Process.Descriptor.Error: CustomStringConvertible {
        public var description: Swift::String {
            switch self {
            case .create(let code):
                return Swift::String("process descriptor creation failed", code: code)
            }
        }
    }

    extension Linux.Kernel.Process.Descriptor.Error {

        public var code: Error::Error.Code {
            switch self {
            case .create(let code): return code
            }
        }
    }

#endif
