#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Submission {

        public enum Queue {}
    }

#endif
