extension Linux.Kernel.File {
    @frozen public enum Clone: Sendable {}
}

#if os(Linux)

    @_spi(Syscall) public import ISO_9945
    import ISO_9945_Kernel_File
    import Error
    import Path
    public import String

    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.File.Clone.Capability {
        public static func probe(
            at path: borrowing Path.Borrowed
        ) throws(Linux.Kernel.File.Clone.Error.Syscall) -> Linux.Kernel.File.Clone.Capability {
            try unsafe path.withUnsafePointer {
                cString throws(Linux.Kernel.File.Clone.Error.Syscall) in
                var statfsBuf = statfs()
                let result = unsafe statfs(
                    UnsafeRawPointer(cString).assumingMemoryBound(to: CChar.self),
                    &statfsBuf
                )

                guard result == 0 else {
                    throw Linux.Kernel.File.Clone.Error.Syscall.platform(
                        code: .posix(errno),
                        operation: .statfs
                    )
                }

                let fsMagic = statfsBuf.f_type
                if fsMagic == 0x9123_683E || fsMagic == 0x5846_5342 {
                    return .reflink
                }

                return .none
            }
        }
    }

    extension Linux.Kernel.File.Clone.Metadata {
        public static func size(
            at path: borrowing Path.Borrowed
        ) throws(Linux.Kernel.File.Clone.Error.Syscall) -> ISO.`9945`.Kernel.File.Size {
            try unsafe path.withUnsafePointer {
                cString throws(Linux.Kernel.File.Clone.Error.Syscall) in
                #if canImport(Glibc)
                    var statBuf = Glibc.stat()
                #elseif canImport(Musl)
                    var statBuf = Musl.stat()
                #endif
                let result = unsafe stat(
                    UnsafeRawPointer(cString).assumingMemoryBound(to: CChar.self),
                    &statBuf
                )

                guard result == 0 else {
                    throw Linux.Kernel.File.Clone.Error.Syscall.platform(
                        code: .posix(errno),
                        operation: .stat
                    )
                }

                return ISO.`9945`.Kernel.File.Size(Int64(statBuf.st_size))
            }
        }
    }

#endif
