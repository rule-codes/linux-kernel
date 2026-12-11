#if os(Linux)

    import ISO_9945
    public import Error

    extension Linux.Kernel.IO.Uring.Wakeup {

        @frozen public enum Error: Swift::Error, Sendable, Equatable, Hashable {

            case eventfd(Error::Error.Code)

            case register(Error::Error.Code)
        }
    }

#endif
