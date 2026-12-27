#if os(Linux)

    @_spi(Syscall) public import ISO_9945
    internal import Cardinal
    internal import Error
    import ISO_9945_Kernel_File
    public import String

    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.File.System {

        public static func stats(
            path: borrowing Path.Borrowed
        ) throws(ISO.`9945`.Kernel.File.System.Stats.Error) -> ISO.`9945`.Kernel.File.System.Stats {
            do throws(Error::Error) {
                return try read(path)
            } catch {
                throw ISO.`9945`.Kernel.File.System.Stats.Error(code: error.code)
            }
        }

        public static func stats(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(ISO.`9945`.Kernel.File.System.Stats.Error) -> ISO.`9945`.Kernel.File.System.Stats {
            var buffer = statfs()
            guard unsafe fstatfs(descriptor._rawValue, &buffer) == 0 else {
                throw ISO.`9945`.Kernel.File.System.Stats.Error(code: .posix(errno))
            }
            return ISO.`9945`.Kernel.File.System.Stats(buffer)
        }

        internal static func read(
            _ path: borrowing Path.Borrowed
        ) throws(Error::Error) -> ISO.`9945`.Kernel.File.System.Stats {
            try unsafe path.withUnsafePointer { cString throws(Error::Error) in
                var buffer = statfs()
                guard unsafe statfs(UnsafeRawPointer(cString).assumingMemoryBound(to: CChar.self), &buffer) == 0 else {
                    throw Error::Error(code: .posix(errno))
                }
                return ISO.`9945`.Kernel.File.System.Stats(buffer)
            }
        }
    }

    extension ISO.`9945`.Kernel.File.System.Stats {

        fileprivate init(_ buffer: statfs) {
            let isValid: UInt64 = 0x20
            let id = buffer.f_fsid.__val
            self.init(
                options: ISO.`9945`.Kernel.File.System.Options(rawValue: UInt64(truncatingIfNeeded: buffer.f_flags) & ~isValid),
                type: ISO.`9945`.Kernel.File.System.Kind(UInt64(UInt32(truncatingIfNeeded: buffer.f_type))),
                blockSize: ISO.`9945`.Kernel.File.System.Block.Size(
                    UInt64(truncatingIfNeeded: buffer.f_frsize)
                ),
                blocks: ISO.`9945`.Kernel.File.System.Block.Count(_unchecked: Cardinal(UInt(buffer.f_blocks))),
                freeBlocks: ISO.`9945`.Kernel.File.System.Block.Count(_unchecked: Cardinal(UInt(buffer.f_bfree))),
                availableBlocks: ISO.`9945`.Kernel.File.System.Block.Count(_unchecked: Cardinal(UInt(buffer.f_bavail))),
                files: ISO.`9945`.Kernel.File.System.File.Count(_unchecked: Cardinal(UInt(buffer.f_files))),
                freeFiles: ISO.`9945`.Kernel.File.System.File.Count(_unchecked: Cardinal(UInt(buffer.f_ffree))),
                fsid: ISO.`9945`.Kernel.File.System.ID(
                    _unchecked: UInt64(UInt32(bitPattern: id.0)) | UInt64(UInt32(bitPattern: id.1)) << 32
                ),
                nameMax: ISO.`9945`.Kernel.File.System.Name.Length(_unchecked: Cardinal(UInt(truncatingIfNeeded: buffer.f_namelen)))
            )
        }
    }

#endif
