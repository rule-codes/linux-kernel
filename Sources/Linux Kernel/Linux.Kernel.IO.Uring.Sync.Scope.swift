#if os(Linux)

    extension Linux.Kernel.IO.Uring.Sync {

        @frozen public enum Scope: Sendable, Hashable {

            case all

            case data
        }
    }

#endif
