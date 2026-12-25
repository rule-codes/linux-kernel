#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Completion.Queue.Entry {
        public var bytes: Bytes { Bytes(entry: self) }

        @frozen public struct Bytes: Sendable {
            let entry: Linux.Kernel.IO.Uring.Completion.Queue.Entry
        }
    }

    extension Linux.Kernel.IO.Uring.Completion.Queue.Entry.Bytes {
        public var transferred: Int? {
            entry.isSuccess ? Int(entry.result) : nil
        }
    }

#endif
