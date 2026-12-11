#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring {

        @safe @frozen public struct Slot: ~Copyable, ~Escapable {
            @usableFromInline
            let pointer: UnsafeMutablePointer<Submission.Queue.Entry>

            @_lifetime(borrow pointer)
            @usableFromInline @unsafe
            init(_ pointer: UnsafeMutablePointer<Submission.Queue.Entry>) {
                unsafe self.pointer = unsafe pointer
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Slot {
        @inlinable
        public var entry: Linux.Kernel.IO.Uring.Submission.Queue.Entry {
            _read { yield unsafe pointer.pointee }
            nonmutating _modify { yield unsafe &pointer.pointee }
        }
    }

#endif
