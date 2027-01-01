#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Params {

        @frozen public struct Submission: Equatable {

            public var thread: Thread

            public init(thread: Thread = Thread()) {
                self.thread = thread
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Params.Submission: Swift.Hashable {}
#endif
