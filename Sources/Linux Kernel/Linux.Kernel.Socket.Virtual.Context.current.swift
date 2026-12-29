#if os(Linux)
    public import ISO_9945
    import ISO_9945_Kernel_Socket
    import Error

    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.Socket.Virtual.Context {

        public static func current() throws(ISO.`9945`.Kernel.Socket.Error) -> Self {
            var context: UInt32 = 0
            guard unsafe swift_vsock_local_context(&context) == 0 else {
                throw ISO.`9945`.Kernel.Socket.Error(code: .posix(errno))
            }
            return Self(rawValue: context)
        }
    }
#endif
