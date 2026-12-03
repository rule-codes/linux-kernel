#if os(Linux)

    public import Linux_Kernel
    public import Linux_Kernel_IO_Standard
    import ISO_9945
    extension Linux.Kernel.IO.Uring.Completion.Queue.Entry {

        public var hasMore: Bool {
            flags.contains(.more)
        }
    }

#endif
