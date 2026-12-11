#if os(Linux)

    public import ISO_9945
    extension Linux.Kernel.IO.Uring {

        @frozen public enum Submission {}
    }

    extension Linux.Kernel.IO.Uring.Submission {

        public typealias Count = Tagged<Linux.Kernel.IO.Uring.Submission, Cardinal>
    }

#endif
