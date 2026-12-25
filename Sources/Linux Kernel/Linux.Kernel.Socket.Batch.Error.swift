#if os(Linux)

    extension Linux.Kernel.Socket.Batch {

        public enum Error: Swift::Error, Sendable, Equatable {
            case full
            case oversized
            case segment
        }
    }

#endif
