#if os(Linux)

    public import Cardinal
    public import ISO_9945
    public import ISO_9945_Kernel_Socket_Address
    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.Socket.Batch {

        @inlinable
        @_lifetime(borrow self)
        public func bytes(at index: Cardinal) throws(Linux.Kernel.Socket.Batch.Error) -> Swift::Span<Byte> {
            guard index < count else { throw .index }
            return span(Int(bitPattern: index))
        }

        @usableFromInline
        @_lifetime(borrow self)
        internal func span(_ index: Int) -> Swift::Span<Byte> {
            let vector = unsafe datagram(index).pointee.vector
            let start = unsafe vector.iov_base.unsafelyUnwrapped.assumingMemoryBound(to: Byte.self)
            let span = unsafe Swift::Span(_unsafeStart: start, count: max(0, vector.iov_len))
            return unsafe _overrideLifetime(span, borrowing: self)
        }

        public func address(
            at index: Cardinal
        ) throws(Linux.Kernel.Socket.Batch.Error) -> (
            address: ISO.`9945`.Kernel.Socket.Address.Storage, length: ISO.`9945`.Kernel.Socket.Address.Length
        ) {
            let header = unsafe header(try position(index)).pointee.header
            var address = ISO.`9945`.Kernel.Socket.Address.Storage()
            if let name = unsafe header.msg_name {
                unsafe address.withUnsafeMutableBytes { destination, size in
                    unsafe destination.copyMemory(from: name, byteCount: Int(min(header.msg_namelen, size)))
                }
            }
            return unsafe (address, ISO.`9945`.Kernel.Socket.Address.Length(UInt(header.msg_namelen)))
        }

        public func isTruncated(at index: Cardinal) throws(Linux.Kernel.Socket.Batch.Error) -> Bool {
            unsafe header(try position(index)).pointee.header.msg_flags & Int32(truncatingIfNeeded: MSG_TRUNC) != 0
        }

        public func segment(at index: Cardinal) throws(Linux.Kernel.Socket.Batch.Error) -> Cardinal? {
            let size = unsafe swift_udp_segment_received(&header(try position(index)).pointee.header)
            return size > 0 ? Cardinal(UInt(size)) : nil
        }
    }

#endif
