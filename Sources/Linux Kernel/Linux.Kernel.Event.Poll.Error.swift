#if os(Linux)

    public import Error

    extension Linux.Kernel.Event.Poll {

        @frozen public enum Error: Swift::Error, Sendable, Equatable, Hashable {

            case create(Error::Error.Code)

            case ctl(Error::Error.Code)

            case wait(Error::Error.Code)

            case interrupted
        }
    }

    extension Linux.Kernel.Event.Poll.Error: CustomStringConvertible {
        public var description: Swift::String {
            switch self {
            case .create(let code):
                return Swift::String("epoll_create1 failed", code: code)

            case .ctl(let code):
                return Swift::String("epoll_ctl failed", code: code)

            case .wait(let code):
                return Swift::String("epoll_wait failed", code: code)

            case .interrupted:
                return "operation interrupted"
            }
        }
    }

#endif
