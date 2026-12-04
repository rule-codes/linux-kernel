#if os(Linux)

    extension Linux.Kernel.IO.Uring.Sync {

        /// What a file sync writes back: the data and all metadata (`fsync`), or the data and only the metadata needed
        /// to read it (`fdatasync`).
        public enum Scope: Sendable, Hashable {

            case all

            case data
        }
    }

#endif
