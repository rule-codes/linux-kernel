#if os(Linux)

    public import ISO_9945
    extension Linux.Kernel.IO.Uring.File {

        public typealias Count = Tagged<Linux.Kernel.IO.Uring.File, Cardinal>
    }

#endif
