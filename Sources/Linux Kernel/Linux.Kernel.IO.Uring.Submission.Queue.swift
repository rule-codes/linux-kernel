#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Submission {

        @frozen public enum Queue {}
    }

#endif
