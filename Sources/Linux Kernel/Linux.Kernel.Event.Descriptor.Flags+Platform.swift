#if os(Linux)

    import Error

    internal import ISO_9945_C_Library

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.Event.Descriptor.Flags {

        public static let cloexec = Self(rawValue: Int32(EFD_CLOEXEC))

        public static let nonblock = Self(rawValue: Int32(EFD_NONBLOCK))

        public static let semaphore = Self(rawValue: Int32(EFD_SEMAPHORE))
    }

#endif
