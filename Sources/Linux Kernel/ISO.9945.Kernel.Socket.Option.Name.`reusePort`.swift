#if os(Linux)

    public import ISO_9945
    public import ISO_9945_Kernel_Socket
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket.Option.Name {

        public static let reusePort = Self(rawValue: SO_REUSEPORT)

        public static let domain = Self(rawValue: SO_DOMAIN)
    }

#endif
