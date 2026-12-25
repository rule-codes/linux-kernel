#if os(Linux)

    public import Cardinal
    public import ISO_9945
    public import ISO_9945_Kernel_Socket_Address
    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.Socket.Batch {

        @_lifetime(borrow self)
        public func bytes(at index: Cardinal) -> Swift::Span<Byte> {
            let vector = unsafe datagrams[position(index)].vector
            let start = unsafe vector.iov_base.unsafelyUnwrapped.assumingMemoryBound(to: Byte.self)
            let span = unsafe Swift::Span(_unsafeStart: start, count: vector.iov_len)
            return unsafe _overrideLifetime(span, borrowing: self)
        }

        public func address(
            at index: Cardinal
        ) -> (address: ISO.`9945`.Kernel.Socket.Address.Storage, length: ISO.`9945`.Kernel.Socket.Address.Length) {
            let position = position(index)
            let length = unsafe Int(headers[position].header.msg_namelen)
            var address = ISO.`9945`.Kernel.Socket.Address.Storage()
            if let name = unsafe headers[position].header.msg_name {
                unsafe address.withUnsafeMutableBytes { destination, size in
                    unsafe destination.copyMemory(from: name, byteCount: min(length, Int(size)))
                }
            }
            return (address, ISO.`9945`.Kernel.Socket.Address.Length(UInt(length)))
        }

        public func isTruncated(at index: Cardinal) -> Bool {
            unsafe headers[position(index)].header.msg_flags & Int32(MSG_TRUNC) != 0
        }

        public func segment(at index: Cardinal) -> Cardinal? {
            let position = position(index)
            let size = unsafe swift_udp_segment_received(&headers[position].header)
            return size > 0 ? Cardinal(UInt(size)) : nil
        }
    }

#endif
