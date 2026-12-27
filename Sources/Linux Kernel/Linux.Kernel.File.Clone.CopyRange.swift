#if os(Linux)

    @_spi(Syscall) public import ISO_9945
    import ISO_9945_Kernel_File
    import Error
    import Path

    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.File.Clone {
        public enum CopyRange {
        }
    }

    extension Linux.Kernel.File.Clone.CopyRange {
        internal static func copy(
            sourceFd: Int32,
            destinationFd: Int32,
            length: ISO.`9945`.Kernel.File.Size
        ) throws(Linux.Kernel.File.Clone.Error.Syscall) {
            var srcOffset = ISO.`9945`.Kernel.File.Offset(0)
            var dstOffset = ISO.`9945`.Kernel.File.Offset(0)
            try copy(length: length) { remaining throws(Linux.Kernel.File.Clone.Error.Syscall) in
                do {
                    return try Linux.Kernel.Copy.Range.copy(
                        fromFd: sourceFd,
                        sourceOffset: &srcOffset,
                        toFd: destinationFd,
                        destOffset: &dstOffset,
                        length: remaining
                    )
                } catch {
                    throw .platform(code: .posix(errno), operation: .copyFileRange)
                }
            }
        }

        internal static func copy(
            length: ISO.`9945`.Kernel.File.Size,
            by step: (ISO.`9945`.Kernel.File.Size) throws(Linux.Kernel.File.Clone.Error.Syscall) -> ISO.`9945`.Kernel.File.Size
        ) throws(Linux.Kernel.File.Clone.Error.Syscall) {
            var remaining = length.underlying
            while remaining > 0 {
                let copied = try step(ISO.`9945`.Kernel.File.Size(remaining)).underlying
                if copied == 0 { return }
                remaining &-= copied
            }
        }
    }

    extension Linux.Kernel.File.Clone.CopyRange {
        public static func copy(
            source: borrowing ISO.`9945`.Kernel.Descriptor,
            destination: borrowing ISO.`9945`.Kernel.Descriptor,
            length: ISO.`9945`.Kernel.File.Size
        ) throws(Linux.Kernel.File.Clone.Error.Syscall) {
            try copy(
                sourceFd: source._rawValue,
                destinationFd: destination._rawValue,
                length: length
            )
        }
    }

#endif
