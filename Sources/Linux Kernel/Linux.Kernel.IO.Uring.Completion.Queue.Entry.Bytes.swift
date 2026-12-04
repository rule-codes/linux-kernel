#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Completion.Queue.Entry {
        public var bytes: Bytes { Bytes(entry: self) }

        public struct Bytes: Sendable {
            let entry: Linux.Kernel.IO.Uring.Completion.Queue.Entry

            init(entry: Linux.Kernel.IO.Uring.Completion.Queue.Entry) {
                self.entry = entry
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Completion.Queue.Entry.Bytes {
        public var transferred: Int? {
            entry.isSuccess ? Int(entry.res) : nil
        }
    }

#endif
