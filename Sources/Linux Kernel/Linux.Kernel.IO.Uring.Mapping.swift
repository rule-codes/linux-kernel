#if os(Linux)

    import Error
    internal import ISO_9945_C_Library

    extension Linux.Kernel.IO.Uring {

        @safe
        @frozen @usableFromInline
        internal struct Mapping: ~Copyable {

            @usableFromInline let base: UnsafeMutableRawPointer
            @usableFromInline let size: Int

            internal init(
                size: Int,
                flags: Int32,
                descriptor: Int32,
                offset: Int64
            ) throws(Linux.Kernel.IO.Uring.Error) {
                guard
                    let base = unsafe mmap(nil, size, PROT_READ | PROT_WRITE, flags, descriptor, Int(offset)),
                    unsafe base != MAP_FAILED
                else {
                    throw .setup(.posix(errno))
                }
                unsafe self.base = unsafe base
                self.size = size
            }

            deinit {
                unsafe munmap(base, size)
            }
        }
    }

#endif
