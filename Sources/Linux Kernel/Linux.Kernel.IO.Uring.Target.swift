#if os(Linux)

    @_spi(Syscall) public import ISO_9945
    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.IO.Uring {

        @frozen public enum Target: ~Copyable, ~Escapable {

            case descriptor(Int32)

            case registered(UInt32)

            case allocate

            case none
        }
    }

    extension Linux.Kernel.IO.Uring.Target {

        @_lifetime(borrow descriptor)
        public init(descriptor: borrowing ISO.`9945`.Kernel.Descriptor) {
            self = .descriptor(descriptor._rawValue)
        }
    }

    extension Linux.Kernel.IO.Uring.Target {

        @usableFromInline
        func apply(
            to sqe: inout Linux.Kernel.IO.Uring.Submission.Queue.Entry
        ) {
            switch self {
            case .descriptor(let fd):
                sqe.setFd(fd)

            case .registered(let index):
                sqe.setFd(Int32(bitPattern: index))
                sqe.flags.insert(.fixedFile)

            case .allocate:
                sqe.setFd(Int32(bitPattern: UInt32.max))
                sqe.flags.insert(.fixedFile)

            case .none:
                sqe.setFd(-1)
            }
        }
    }

#endif
