#if os(Linux)
    import Testing

    import Error
    import Memory
    @testable import Linux_Kernel

    import ISO_9945
    private typealias Kernel = Linux.Kernel

    #if canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #endif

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
    }
#endif
