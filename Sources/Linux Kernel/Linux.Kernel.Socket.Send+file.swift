#if os(Linux)

    @_spi(Syscall) public import ISO_9945
    import ISO_9945_Kernel_Socket
    import Error
    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.Socket.Send {

        public static func file(
            _ file: borrowing ISO.`9945`.Kernel.Descriptor,
            offset: inout ISO.`9945`.Kernel.File.Offset,
            count: ISO.`9945`.Kernel.File.Size,
            to socket: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> ISO.`9945`.Kernel.File.Size {
            var position = off_t(offset.underlying)
            let result = unsafe sendfile(socket._rawValue, file._rawValue, &position, size_t(Int(count)))
            guard result >= 0 else {
                throw ISO.`9945`.Kernel.Socket.Error(code: .posix(errno))
            }
            offset = ISO.`9945`.Kernel.File.Offset(Int64(position))
            return ISO.`9945`.Kernel.File.Size(Int64(result))
        }
    }

#endif
