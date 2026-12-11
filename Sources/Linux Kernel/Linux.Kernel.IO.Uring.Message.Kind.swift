#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Message {

        @frozen public enum Kind: UInt32, Sendable {

            case data = 0

            case sendDescriptor = 1
        }
    }

#endif
