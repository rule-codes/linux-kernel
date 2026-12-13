#if os(Linux)

    public import ISO_9945

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.IO.Uring.Buffer.Ring {

        // swift-linter:disable:next unfrozen public type
        // REASON: Its stored C value comes from an internal import, which a frozen struct cannot name.
        public struct Entry: Sendable {

            internal var cValue: io_uring_buf

            internal init(_ cValue: io_uring_buf) {
                self.cValue = cValue
            }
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
