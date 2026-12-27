#if os(Linux)

    public import ISO_9945
    import CPU

    internal import ISO_9945_C_Library

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.IO.Uring.Buffer {

        @safe
        @frozen public struct Ring: ~Copyable {

            @usableFromInline let mapping: Linux.Kernel.IO.Uring.Mapping
            @usableFromInline let base: UnsafeMutablePointer<Entry>
            @usableFromInline let shared: UnsafeMutablePointer<UInt16>

            public let entries: Count

            @usableFromInline var tail: UInt16 = 0
        }
    }

    extension Linux.Kernel.IO.Uring.Buffer.Ring {

        public init(entries: Count) throws(Linux.Kernel.IO.Uring.Error) {
            let mapping = try Linux.Kernel.IO.Uring.Mapping(
                size: Int(entries.rawValue) &* MemoryLayout<Entry>.stride,
                flags: MAP_PRIVATE | MAP_ANONYMOUS,
                descriptor: -1,
                offset: 0
            )
            // SAFETY: the mapping holds `entries` slots of `io_uring_buf`, and the tail is a field of the first.
            unsafe self.base = unsafe mapping.base.assumingMemoryBound(to: Entry.self)
            // SAFETY: the tail is the `resv` field of the first slot, at a fixed offset inside the mapping.
            unsafe self.shared = unsafe mapping.base.advanced(by: Int(swift_io_uring_buf_ring_tail_offset))
                .assumingMemoryBound(to: UInt16.self)
            self.mapping = mapping
            self.entries = entries
            self.tail = 0
        }
    }

    extension Linux.Kernel.IO.Uring.Buffer.Ring {

        @unsafe
        public mutating func add(
            address: UnsafeMutableRawPointer,
            length: Linux.Kernel.IO.Uring.Length,
            index: Linux.Kernel.IO.Uring.Buffer.Index
        ) {
            let slot = Int(tail & entries.mask)
            // SAFETY: `slot` is the tail masked by the ring's mask, so it lies inside the mapping. Only the fields
            // `addr`, `len` and `bid` are written: the `resv` field of the first slot holds the shared tail.
            let entry = unsafe base.advanced(by: slot)
            unsafe entry.pointee.cValue.addr = UInt64(UInt(bitPattern: address))
            unsafe entry.pointee.cValue.len = length.underlying
            unsafe entry.pointee.cValue.bid = index.cValue
            tail &+= 1
        }

        public func advance() {
            unsafe CPU.Atomic.store(shared, tail, ordering: .releasing)
        }

        public func registration(
            group: Linux.Kernel.IO.Uring.Buffer.Group,
            options: Options = []
        ) -> Registration {
            unsafe Registration(
                address: UnsafeRawPointer(base),
                entries: entries,
                group: group,
                options: options
            )
        }
    }

#endif
