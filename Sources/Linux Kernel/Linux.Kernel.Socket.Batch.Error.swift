#if os(Linux)

    extension Linux.Kernel.Socket.Batch {

        public enum Error: Swift::Error, Equatable {
            case size
            case full
            case oversized
            case segment
            case address
            case index
        }
    }

#endif
