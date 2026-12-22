#if os(Linux)

    public import ISO_9945
    public import ISO_9945_Kernel_File

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.File.At.Options {

        public static let emptyPath = Self(rawValue: Int32(AT_EMPTY_PATH))
    }

#endif
