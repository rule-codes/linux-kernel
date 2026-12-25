#if os(Linux)

    import ISO_9945
    public import Error
    internal import ISO_9945_C_Library

    extension Linux.Kernel.IO.Uring {

        @frozen public enum Error: Swift::Error, Equatable, Hashable {

            case setup(Error::Error.Code)

            case enter(Error::Error.Code)

            case register(Error::Error.Code)

            case interrupted

            case expired
        }
    }

    extension Linux.Kernel.IO.Uring.Error {

        public var code: Error::Error.Code {
            switch self {
            case .setup(let code): code
            case .enter(let code): code
            case .register(let code): code
            case .interrupted: .EINTR
            case .expired: .posix(ETIME)
            }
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

            case .expired:
                return "io_uring_enter reached its time limit"
            }
        }
    }

#endif
