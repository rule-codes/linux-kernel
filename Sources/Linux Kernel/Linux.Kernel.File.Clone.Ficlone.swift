#if os(Linux)

    @_spi(Syscall) public import ISO_9945
    import ISO_9945_Kernel_File
    import Error
    import Path

    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif
    internal import Linux_Kernel_Shims

    private let _FICLONE: UInt = 0x4004_9409

    extension Linux.Kernel.File.Clone {
        @frozen public enum Ficlone {
        }
    }

    extension Linux.Kernel.File.Clone.Ficlone {
        internal static func attempt(
            sourceFd: Int32,
            destinationFd: Int32
        ) throws(Linux.Kernel.File.Clone.Error.Syscall) -> Bool {
            let result = ioctl(destinationFd, _FICLONE, sourceFd)

            if result == 0 {
                return true
            }

            let err = errno
            if err == EOPNOTSUPP || err == ENOTSUP || err == EINVAL || err == EXDEV {
                return false
            }

            throw .platform(code: .posix(err), operation: .ficlone)
        }
    }

    extension Linux.Kernel.File.Clone.Ficlone {
        public static func attempt(
            source: borrowing ISO.`9945`.Kernel.Descriptor,
            destination: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Linux.Kernel.File.Clone.Error.Syscall) -> Bool {
            try attempt(sourceFd: source._rawValue, destinationFd: destination._rawValue)
        }
    }

#endif
