#if os(Linux)

    public import Cardinal
    @_spi(Syscall) public import ISO_9945
    import ISO_9945_Kernel_Socket
    import Error
    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.Socket.Batch {

        public mutating func send(
            on socket: borrowing ISO.`9945`.Kernel.Descriptor,
            after sent: Cardinal = 0,
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            guard sent < count else { return 0 }
            let first = Int(bitPattern: sent)
            let queued = Int(bitPattern: count)
            let result = unsafe swift_sendmmsg(
                socket._rawValue,
                header(first),
                UInt32(truncatingIfNeeded: queued &- first),
                Int32(options)
            )
            guard result >= 0 else {
                throw ISO.`9945`.Kernel.Socket.Error(code: .posix(errno))
            }
            return Cardinal(UInt(result))
        }

        public mutating func receive(
            on socket: borrowing ISO.`9945`.Kernel.Descriptor,
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            count = 0
            for index in unsafe headers.indices {
                reset(index)
                let header = unsafe header(index)
                unsafe header.pointee.header.msg_name = address(index)
                unsafe header.pointee.header.msg_namelen = .init(truncatingIfNeeded: MemoryLayout<sockaddr_storage>.size)
                unsafe header.pointee.header.msg_control = control(index)
                unsafe header.pointee.header.msg_controllen = .init(
                    truncatingIfNeeded: MemoryLayout<(UInt64, UInt64, UInt64, UInt64)>.size
                )
            }
            let result = unsafe swift_recvmmsg(
                socket._rawValue,
                headers.baseAddress,
                UInt32(truncatingIfNeeded: headers.count),
                Int32(options)
            )
            guard result >= 0 else {
                throw ISO.`9945`.Kernel.Socket.Error(code: .posix(errno))
            }
            for index in unsafe headers.indices.prefix(Int(result)) {
                unsafe vector(index).pointee.iov_len = min(
                    Int(header(index).pointee.length),
                    Int(bitPattern: capacity)
                )
            }
            count = Cardinal(UInt(result))
            return count
        }
    }

#endif
