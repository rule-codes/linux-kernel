#if os(Linux)

    public import ISO_9945

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.IO.Uring.Buffer.Ring {

        public struct Entry: Sendable {

            internal var cValue: io_uring_buf
        }
    }

    extension Linux.Kernel.IO.Uring.Buffer.Ring.Entry {

        public var address: UInt64 { cValue.addr }

        public var length: Linux.Kernel.IO.Uring.Length {
            Linux.Kernel.IO.Uring.Length(cValue.len)
        }

        public var index: Linux.Kernel.IO.Uring.Buffer.Index {
            Linux.Kernel.IO.Uring.Buffer.Index(rawValue: cValue.bid)
        }
    }

#endif
