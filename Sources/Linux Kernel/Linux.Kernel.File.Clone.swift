extension Linux.Kernel.File {
    public enum Clone: Sendable {}
}

#if os(Linux)

    @_spi(Syscall) public import ISO_9945
    import ISO_9945_Kernel_File
    import Error
    import Path
    public import String

    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.File.Clone.Capability {
        public static func probe(
            at path: borrowing Path.Borrowed
        ) throws(Linux.Kernel.File.Clone.Error.Syscall) -> Linux.Kernel.File.Clone.Capability {
            let stats: ISO.`9945`.Kernel.File.System.Stats
            do throws(Error::Error) {
                stats = try Linux.Kernel.File.System.read(path)
            } catch {
                throw .platform(code: error.code, operation: .statfs)
            }
            return Self(stats.type)
        }

        internal init(_ kind: ISO.`9945`.Kernel.File.System.Kind?) {
            self = kind == .btrfs || kind == .xfs ? .reflink : .none
        }
    }

    extension Linux.Kernel.File.Clone.Metadata {
        public static func size(
            at path: borrowing Path.Borrowed
        ) throws(Linux.Kernel.File.Clone.Error.Syscall) -> ISO.`9945`.Kernel.File.Size {
            try unsafe path.withUnsafePointer {
                cString throws(Linux.Kernel.File.Clone.Error.Syscall) in
                var statBuf = ISO_9945_C_Library.stat()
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
