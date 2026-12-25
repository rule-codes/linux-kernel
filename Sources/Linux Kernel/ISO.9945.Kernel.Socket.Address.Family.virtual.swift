#if os(Linux)

    public import ISO_9945
    public import ISO_9945_Kernel_Socket_Address
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket.Address.Family {

        public static let virtual = Self(rawValue: Int32(AF_VSOCK))
    }

#endif
