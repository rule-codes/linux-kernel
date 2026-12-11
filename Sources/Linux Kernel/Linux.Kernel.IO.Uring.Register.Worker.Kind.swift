#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register.Worker {

        @frozen public enum Kind: UInt32, Sendable {

            case bound = 0

            case unbound = 1
        }
    }

#endif
