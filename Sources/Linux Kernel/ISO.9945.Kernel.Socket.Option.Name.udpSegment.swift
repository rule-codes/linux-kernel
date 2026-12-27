#if os(Linux)

    public import ISO_9945
    public import ISO_9945_Kernel_Socket
    internal import Linux_Kernel_Shims

    extension ISO.`9945`.Kernel.Socket.Option.Name {

        public static let udpSegment = Self(rawValue: Int32(truncatingIfNeeded: swift_udp_segment))

        public static let udpReceiveOffload = Self(rawValue: Int32(truncatingIfNeeded: swift_udp_gro))
    }

#endif
