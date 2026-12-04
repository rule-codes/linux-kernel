#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Completion.Queue.Entry {

        public var hasMore: Bool {
            flags.contains(.more)
        }
    }

#endif
