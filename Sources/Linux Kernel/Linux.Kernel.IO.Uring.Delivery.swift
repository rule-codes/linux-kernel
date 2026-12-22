#if os(Linux)

    extension Linux.Kernel.IO.Uring {

        @frozen public enum Delivery: Hashable {

            case single

            case multishot
        }
    }

#endif
