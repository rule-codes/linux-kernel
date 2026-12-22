#if os(Linux)

    import ISO_9945
    public import Error

    extension Linux.Kernel.IO.Uring {

        @frozen public enum Error: Swift::Error, Sendable, Equatable, Hashable {

            case setup(Error::Error.Code)

            case enter(Error::Error.Code)

            case register(Error::Error.Code)

            case interrupted
        }
    }

    extension Linux.Kernel.IO.Uring.Error: CustomStringConvertible {
        public var description: Swift::String {
            switch self {
            case .setup(let code):
                return Swift::String("io_uring_setup failed", code: code)

            case .enter(let code):
                return Swift::String("io_uring_enter failed", code: code)

            case .register(let code):
                return Swift::String("io_uring_register failed", code: code)

            case .interrupted:
                return "operation interrupted"
            }
        }
    }

#endif
