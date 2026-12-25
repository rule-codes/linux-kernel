#if os(Linux)

    @_spi(Syscall) import ISO_9945
    import Error

    internal import ISO_9945_C_Library

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.IO.Uring {

        public func supports(_ opcode: Opcode) throws(Linux.Kernel.IO.Uring.Error) -> Bool {
            let result = swift_io_uring_probe(ringDescriptor._rawValue, .init(opcode))
            guard result >= 0 else {
                let code = Error::Error.Code.posix(errno)
                if code.posix == EINVAL { return false }
                throw .register(code)
            }
            return result == 1
        }
    }

#endif
