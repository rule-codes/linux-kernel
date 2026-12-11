#if os(Linux)

    extension Linux.Kernel.IO.Uring {

        @frozen public enum Delivery: Sendable, Hashable {

            case single

            case multishot
        }
    }

#endif
