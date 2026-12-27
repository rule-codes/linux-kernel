#if os(Linux)

    public import ISO_9945
    public import ISO_9945_Kernel_Socket
    internal import Linux_Kernel_Shims

    extension ISO.`9945`.Kernel.Socket.Option.Level {

        public static let udp = Self(rawValue: Int32(truncatingIfNeeded: swift_sol_udp))
    }

#endif
