#if os(Linux)

    @_spi(Syscall) public import ISO_9945
    import Error
    public import Path
    public import String

    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel {

        @frozen public enum Inotify: Sendable {}
    }

    extension Linux.Kernel.Inotify {

        public static func create(
            options: Options = [.cloexec, .nonblock]
        ) throws(Linux.Kernel.Inotify.Error) -> ISO.`9945`.Kernel.Descriptor {
            let fd = inotify_init1(Int32(options))
            guard fd >= 0 else { throw .create(.posix(errno)) }
            return ISO.`9945`.Kernel.Descriptor(_rawValue: fd)
        }

        public static func add(
            watch path: borrowing Path.Borrowed,
            mask: Mask,
            to inotify: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Linux.Kernel.Inotify.Error) -> Watch {
            let descriptor = inotify._rawValue
            return try unsafe path.withUnsafePointer { pointer throws(Linux.Kernel.Inotify.Error) in
                let wd = unsafe inotify_add_watch(
                    descriptor,
                    UnsafeRawPointer(pointer).assumingMemoryBound(to: CChar.self),
                    UInt32(mask)
                )
                guard wd >= 0 else {
                    let code = errno
                    if code == ENOSPC { throw .limit }
                    throw .add(.posix(code))
                }
                return Watch(rawValue: wd)
            }
        }

        public static func remove(
            _ watch: Watch,
            from inotify: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Linux.Kernel.Inotify.Error) {
            guard inotify_rm_watch(inotify._rawValue, Int32(watch)) == 0 else {
                throw .remove(.posix(errno))
            }
        }

        public static func read(
            from inotify: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Linux.Kernel.Inotify.Error) -> [Event] {
            var buffer = [UInt8](repeating: 0, count: 16384)
            let descriptor = inotify._rawValue
            let count = buffer.withUnsafeMutableBytes { bytes in
                unsafe ISO_9945_C_Library.read(descriptor, bytes.baseAddress, bytes.count)
            }
            guard count >= 0 else {
                let code = errno
                if code == EAGAIN { throw .wouldBlock }
                throw .read(.posix(code))
            }
            return try Event.decode(buffer.span.extracting(first: count))
        }
    }

#endif
