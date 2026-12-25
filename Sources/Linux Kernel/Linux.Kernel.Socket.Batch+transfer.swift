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
                headers.baseAddress.unsafelyUnwrapped + first,
                UInt32(queued - first),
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
            let number = Int(bitPattern: slots)
            for index in 0..<number {
                reset(index)
                let datagram = unsafe datagram(index)
                unsafe headers[index].header.msg_name = UnsafeMutableRawPointer(
                    datagram.pointer(to: \.address).unsafelyUnwrapped
                )
                unsafe headers[index].header.msg_namelen = socklen_t(MemoryLayout<sockaddr_storage>.size)
                unsafe headers[index].header.msg_control = UnsafeMutableRawPointer(
                    datagram.pointer(to: \.control).unsafelyUnwrapped
                )
                unsafe headers[index].header.msg_controllen = numericCast(
                    MemoryLayout<(UInt64, UInt64, UInt64, UInt64)>.size
                )
            }
            let result = unsafe swift_recvmmsg(
                socket._rawValue,
                headers.baseAddress.unsafelyUnwrapped,
                UInt32(number),
                Int32(options)
            )
            guard result >= 0 else {
                throw ISO.`9945`.Kernel.Socket.Error(code: .posix(errno))
            }
            for index in 0..<Int(result) {
                unsafe datagram(index).pointee.vector.iov_len = min(
                    Int(headers[index].length),
                    Int(bitPattern: capacity)
                )
            }
            count = Cardinal(UInt(result))
            return count
        }
    }

#endif
