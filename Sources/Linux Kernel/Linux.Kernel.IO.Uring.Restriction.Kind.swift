#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Restriction {

        @frozen public enum Kind: UInt16, Sendable {

            case registerOperation = 0

            case entryOperation = 1

            case entryFlagsAllowed = 2

            case entryFlagsRequired = 3
        }
    }

#endif
