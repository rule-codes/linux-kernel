#if os(Linux)

    extension Linux.Kernel.IO.Uring.Sync {

        @frozen public enum Scope: Hashable {

            case all

            case data
        }
    }

#endif
