#if os(Linux)
    public import Cardinal
    @_spi(Syscall) public import ISO_9945
    import ISO_9945_Kernel_Socket
    import Error

    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.Socket.Batch {

        @unsafe
        public static func send(
            _ messages: UnsafeMutableBufferPointer<Message>,
            on socket: borrowing ISO.`9945`.Kernel.Descriptor,
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            let fd = socket._rawValue
            let result = unsafe messages.withMemoryRebound(to: swift_mmsghdr.self) { headers in
                unsafe swift_sendmmsg(fd, headers.baseAddress, UInt32(clamping: headers.count), Int32(options))
            }
            guard result >= 0 else {
                throw ISO.`9945`.Kernel.Socket.Error(code: .posix(errno))
            }
            return Cardinal(UInt(result))
        }

        @unsafe
        public static func receive(
            _ messages: UnsafeMutableBufferPointer<Message>,
            on socket: borrowing ISO.`9945`.Kernel.Descriptor,
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            let fd = socket._rawValue
            let result = unsafe messages.withMemoryRebound(to: swift_mmsghdr.self) { headers in
                unsafe swift_recvmmsg(fd, headers.baseAddress, UInt32(clamping: headers.count), Int32(options))
            }
            guard result >= 0 else {
                throw ISO.`9945`.Kernel.Socket.Error(code: .posix(errno))
            }
            return Cardinal(UInt(result))
        }
    }
#endif
