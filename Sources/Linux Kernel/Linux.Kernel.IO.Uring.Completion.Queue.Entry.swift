#if os(Linux)

    public import ISO_9945
    public import Error

    internal import ISO_9945_C_Library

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

        public var result: Int32 {
            cValue.res
        }

        public var flags: Options {
            Options(rawValue: cValue.flags)
        }
    }

    extension Linux.Kernel.IO.Uring.Completion.Queue.Entry {

        public var isSuccess: Bool {
            result >= 0
        }

        public var isError: Bool {
            result < 0
        }

        public var isCancelled: Bool {
            result &+ ECANCELED == 0
        }

        public var isExpired: Bool {
            result &+ ETIME == 0
        }

        public var errorCode: Error::Error.Code? {
            isError && result > .min ? .posix(-result) : nil
        }
    }

#endif
