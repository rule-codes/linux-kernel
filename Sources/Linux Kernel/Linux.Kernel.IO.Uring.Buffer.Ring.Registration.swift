#if os(Linux)

    import ISO_9945

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.IO.Uring.Buffer.Ring {

        // swift-linter:disable:next unfrozen public type
        // REASON: Its stored C value comes from an internal import, which a frozen struct cannot name.
        public struct Registration: Sendable {

            internal var cValue: io_uring_buf_reg

            internal init(_ cValue: io_uring_buf_reg) {
                self.cValue = cValue
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Buffer.Ring.Registration {

        public init(group: Linux.Kernel.IO.Uring.Buffer.Group) {
            var value = io_uring_buf_reg()
            value.bgid = group.rawValue
            self.init(value)
        }

        @unsafe
        internal init(
            address: UnsafeRawPointer,
            entries: Linux.Kernel.IO.Uring.Buffer.Ring.Count,
            group: Linux.Kernel.IO.Uring.Buffer.Group,
            options: Linux.Kernel.IO.Uring.Buffer.Ring.Options
        ) {
            var value = io_uring_buf_reg()
            value.ring_addr = UInt64(UInt(bitPattern: address))
            value.ring_entries = UInt32(entries.rawValue)
            value.bgid = group.rawValue
            value.flags = options.rawValue
            self.init(value)
        }

        public var group: Linux.Kernel.IO.Uring.Buffer.Group {
            Linux.Kernel.IO.Uring.Buffer.Group(rawValue: cValue.bgid)
        }

        public var entries: Linux.Kernel.IO.Uring.Buffer.Ring.Count {
            Linux.Kernel.IO.Uring.Buffer.Ring.Count(_unchecked: UInt16(truncatingIfNeeded: cValue.ring_entries))
        }

        public var options: Linux.Kernel.IO.Uring.Buffer.Ring.Options {
            Linux.Kernel.IO.Uring.Buffer.Ring.Options(rawValue: cValue.flags)
        }
    }

#endif
