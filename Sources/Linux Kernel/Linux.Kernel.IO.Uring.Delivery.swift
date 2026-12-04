#if os(Linux)

    extension Linux.Kernel.IO.Uring {

        /// How many completions one request posts: one, or one per event until it is cancelled (multishot).
        public enum Delivery: Sendable, Hashable {

            case single

            case multishot
        }
    }

#endif
