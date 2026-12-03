#if os(Linux)

    public import Linux_Kernel
    public import Linux_Kernel_IO_Standard
    public import ISO_9945
    extension Linux.Kernel.IO.Uring {

        public enum Completion {}
    }

    extension Linux.Kernel.IO.Uring.Completion {

        public typealias Count = Tagged<Linux.Kernel.IO.Uring.Completion, Cardinal>
    }

#endif
