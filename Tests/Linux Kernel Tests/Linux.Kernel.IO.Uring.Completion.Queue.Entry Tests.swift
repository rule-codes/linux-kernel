#if os(Linux)
    import Testing

    import Error
    import Memory
    @testable import Linux_Kernel

    import ISO_9945
    private typealias Kernel = Linux.Kernel

    import ISO_9945_C_Library

    #if canImport(Linux_Kernel_Shims)
        import Linux_Kernel_Shims
    #endif

    extension Kernel.IO.Uring.Completion.Queue.Entry {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Kernel.IO.Uring.Completion.Queue.Entry.Test.Unit {
        @Test func `a completion with ETIME is expired and not cancelled`() {
            var raw = io_uring_cqe()
            raw.res = -ETIME
            let entry = Kernel.IO.Uring.Completion.Queue.Entry(raw)
            #expect(entry.isExpired)
            #expect(!entry.isCancelled)
            #expect(entry.isError)
        }

        @Test func `a cancelled completion is not expired`() {
            var raw = io_uring_cqe()
            raw.res = -ECANCELED
            let entry = Kernel.IO.Uring.Completion.Queue.Entry(raw)
            #expect(!entry.isExpired)
            #expect(entry.isCancelled)
        }

        @Test func `the smallest result, which another ring can send, is an error without a code`() {
            var raw = io_uring_cqe()
            raw.res = .min
            let entry = Kernel.IO.Uring.Completion.Queue.Entry(raw)
            #expect(entry.isError)
            #expect(entry.errorCode == nil)
            #expect(!entry.isCancelled)
            #expect(!entry.isExpired)
            raw.res = .min + 1
            #expect(Kernel.IO.Uring.Completion.Queue.Entry(raw).errorCode == .posix(.max))
        }

        @Test func `a completion names a buffer only when the kernel picked one`() {
            var raw = io_uring_cqe()
            raw.flags = 7 << 16
            #expect(Kernel.IO.Uring.Completion.Queue.Entry(raw).buffer.index == nil)
            raw.flags |= 1
            #expect(Kernel.IO.Uring.Completion.Queue.Entry(raw).buffer.index == 7)
        }
    }
#endif
