#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Completion {

        public enum Queue {}
    }

#endif
