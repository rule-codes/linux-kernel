#if os(Linux)

    @_spi(Syscall) public import ISO_9945
    import ISO_9945_Kernel_File
    import Error

    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.Copy {

        public enum Range: Sendable {}
    }

    extension Linux.Kernel.Copy.Range {

        internal static func copy(
            fromFd sourceFd: Int32,
            sourceOffset: inout ISO.`9945`.Kernel.File.Offset,
            toFd destinationFd: Int32,
            destOffset: inout ISO.`9945`.Kernel.File.Offset,
            length: ISO.`9945`.Kernel.File.Size
        ) throws(ISO.`9945`.Kernel.Copy.Error) -> ISO.`9945`.Kernel.File.Size {
            guard length >= .zero else {
                throw .platform(code: .posix(EINVAL))
            }
            var srcOff = off_t(sourceOffset.underlying)
            var dstOff = off_t(destOffset.underlying)

            let result = unsafe Int(
                swift_copy_file_range(
                    sourceFd,
                    &srcOff,
                    destinationFd,
                    &dstOff,
                    size_t(Int(length)),
                    0
                )
            )

            guard result >= 0 else {
                throw ISO.`9945`.Kernel.Copy.Error(posixErrno: errno)
            }

            sourceOffset = ISO.`9945`.Kernel.File.Offset(Int64(srcOff))
            destOffset = ISO.`9945`.Kernel.File.Offset(Int64(dstOff))
            return ISO.`9945`.Kernel.File.Size(Int64(result))
        }

        public static func copy(
            from source: borrowing ISO.`9945`.Kernel.Descriptor,
            sourceOffset: inout ISO.`9945`.Kernel.File.Offset,
            to destination: borrowing ISO.`9945`.Kernel.Descriptor,
            destOffset: inout ISO.`9945`.Kernel.File.Offset,
            length: ISO.`9945`.Kernel.File.Size
        ) throws(ISO.`9945`.Kernel.Copy.Error) -> ISO.`9945`.Kernel.File.Size {
            try copy(
                fromFd: source._rawValue,
                sourceOffset: &sourceOffset,
                toFd: destination._rawValue,
                destOffset: &destOffset,
                length: length
            )
        }
    }

#endif
