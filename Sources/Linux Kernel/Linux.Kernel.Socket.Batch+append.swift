#if os(Linux)

    public import Cardinal
    public import ISO_9945
    public import ISO_9945_Kernel_Socket_Address
    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.Socket.Batch {

        public mutating func append(
            _ bytes: Swift::Span<Byte>,
            segment: Cardinal? = nil
        ) throws(Linux.Kernel.Socket.Batch.Error) {
            guard count < slots else { throw .full }
            guard bytes.count <= Int(bitPattern: capacity) else { throw .oversized }
            var size: UInt16 = 0
            if let segment {
                guard segment > 0, let exact = UInt16(exactly: Int(bitPattern: segment)) else { throw .segment }
                size = exact
            }
            let index = Int(bitPattern: count)
            reset(index)
            let datagram = unsafe datagram(index)
            bytes.withUnsafeBytes { source in
                if let target = unsafe datagram.pointee.vector.iov_base {
                    unsafe UnsafeMutableRawBufferPointer(start: target, count: source.count).copyMemory(from: source)
                }
            }
            unsafe datagram.pointee.vector.iov_len = bytes.count
            if size > 0 {
                let control = unsafe UnsafeMutableRawPointer(datagram.pointer(to: \.control).unsafelyUnwrapped)
                    .assumingMemoryBound(to: UInt64.self)
                unsafe swift_udp_segment_set(&headers[index].header, control, size)
            }
            count += 1
        }

        public mutating func append(
            _ bytes: Swift::Span<Byte>,
            to address: ISO.`9945`.Kernel.Socket.Address.Storage,
            length: ISO.`9945`.Kernel.Socket.Address.Length,
            segment: Cardinal? = nil
        ) throws(Linux.Kernel.Socket.Batch.Error) {
            let index = Int(bitPattern: count)
            try append(bytes, segment: segment)
            let name = unsafe UnsafeMutableRawPointer(datagram(index).pointer(to: \.address).unsafelyUnwrapped)
            unsafe address.withUnsafeBytes { source, size in
                unsafe name.copyMemory(from: source, byteCount: Int(size))
            }
            unsafe headers[index].header.msg_name = name
            unsafe headers[index].header.msg_namelen = socklen_t(Int(bitPattern: length.underlying))
        }
    }

#endif
