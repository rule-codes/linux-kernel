#if os(Linux)

    @_spi(Syscall) public import ISO_9945
    public import ISO_9945_Kernel_File
    public import Path
    public import String

    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.File.Statx {

        public static func get(
            path: borrowing Path.Borrowed,
            mask: Mask = .basicStats,
            options: ISO.`9945`.Kernel.File.At.Options = []
        ) throws(Error) -> Self {
            var result = Self()
            try unsafe path.withUnsafePointer { pointer throws(Error) in
                let status = unsafe swift_statx(
                    AT_FDCWD,
                    UnsafeRawPointer(pointer).assumingMemoryBound(to: CChar.self),
                    Int32(options),
                    UInt32(mask),
                    &result.cValue
                )
                guard status == 0 else { throw .current() }
            }
            return result
        }

        public static func get(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            mask: Mask = .basicStats
        ) throws(Error) -> Self {
            var result = Self()
            let status = unsafe swift_statx(descriptor._rawValue, "", AT_EMPTY_PATH, UInt32(mask), &result.cValue)
            guard status == 0 else { throw .current() }
            return result
        }
    }

#endif
