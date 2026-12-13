#if os(Linux)

    public import ISO_9945
    public import Error

    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.IO.Uring.Completion.Queue {

        // swift-linter:disable:next unfrozen public type
        // REASON: Its stored C value comes from an internal import, which a frozen struct cannot name.
        public struct Entry: Sendable {

            internal let cValue: io_uring_cqe

            internal init(_ cValue: io_uring_cqe) {
                self.cValue = cValue
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Completion.Queue.Entry {

        public var data: Linux.Kernel.IO.Uring.Operation.Data {
            Linux.Kernel.IO.Uring.Operation.Data(_unchecked: cValue.user_data)
        }

        @usableFromInline
        internal var res: Int32 {
            cValue.res
        }

        public var flags: Options {
            Options(rawValue: cValue.flags)
        }
    }

    extension Linux.Kernel.IO.Uring.Completion.Queue.Entry {

        public var isSuccess: Bool {
            res >= 0
        }

        public var isError: Bool {
            res < 0
        }

        public var isCancelled: Bool {
            res == -Int32(ECANCELED)
        }

        public var isExpired: Bool {
            res == -Int32(ETIME)
        }

        public var errorCode: Error::Error.Code? {
            isError ? .posix(-res) : nil
        }
    }

#endif
