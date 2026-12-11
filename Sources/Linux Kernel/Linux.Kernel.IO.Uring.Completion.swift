#if os(Linux)

    public import ISO_9945
    extension Linux.Kernel.IO.Uring {

        @frozen public enum Completion {}
    }

    extension Linux.Kernel.IO.Uring.Completion {

        public typealias Count = Tagged<Linux.Kernel.IO.Uring.Completion, Cardinal>
    }

#endif
