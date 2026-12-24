#if os(Linux)

    public import Error

    extension Linux.Kernel.Inotify {

        @frozen public enum Error: Swift::Error, Equatable, Hashable {

            case create(Error::Error.Code)

            case add(Error::Error.Code)

            case remove(Error::Error.Code)

            case read(Error::Error.Code)

            case limit

            case truncated

            case wouldBlock
        }
    }

    extension Linux.Kernel.Inotify.Error: CustomStringConvertible {
        public var description: Swift::String {
            switch self {
            case .create(let code):
                return Swift::String("inotify_init1 failed", code: code)

            case .add(let code):
                return Swift::String("inotify_add_watch failed", code: code)

            case .remove(let code):
                return Swift::String("inotify_rm_watch failed", code: code)

            case .read(let code):
                return Swift::String("inotify read failed", code: code)

            case .limit:
                return "the user's limit on inotify watches is reached"

            case .truncated:
                return "inotify buffer ends inside an event"

            case .wouldBlock:
                return "operation would block"
            }
        }
    }

#endif
