#if os(Linux)

    public import ISO_9945
    import ISO_9945_Kernel_Socket
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket.Message.Options {

        public static let more = Self(rawValue: Int32(truncatingIfNeeded: MSG_MORE))

        public static let confirm = Self(rawValue: Int32(truncatingIfNeeded: MSG_CONFIRM))

        public static let waitForOne = Self(rawValue: 0x10000)
    }

#endif
