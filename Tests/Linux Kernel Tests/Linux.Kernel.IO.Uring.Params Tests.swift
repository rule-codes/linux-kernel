#if os(Linux)
    import CPU
    import Cardinal
    import Difference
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

    extension Kernel.IO.Uring.Params {
        enum Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Kernel.IO.Uring.Params.Test.Unit {
        @Test
        func `Params default init produces zeroed state`() {
            let params = Kernel.IO.Uring.Params()
            #expect(params.sqEntries.underlying == Cardinal.zero)
            #expect(params.cqEntries.underlying == Cardinal.zero)
            #expect(params.flags.isEmpty)
        }

        @Test
        func `Params init with flags`() {
            let params = Kernel.IO.Uring.Params(flags: .sqPoll)
            #expect(params.flags == .sqPoll)
        }

        @Test
        func `Params is Sendable`() {
            let params: any Sendable = Kernel.IO.Uring.Params()
            #expect(params is Kernel.IO.Uring.Params)
        }

        @Test
        func `Params is Equatable`() {
            let a = Kernel.IO.Uring.Params()
            let b = Kernel.IO.Uring.Params()
            let c = Kernel.IO.Uring.Params(flags: .sqPoll)
            #expect(a == b)
            #expect(a != c)
        }
    }

    extension Kernel.IO.Uring.Params.Test.`Edge Case` {
        @Test
        func `Params with multiple flags`() {
            let flags: Kernel.IO.Uring.Setup.Options = [.ioPoll, .sqPoll, .sqAff]
            let params = Kernel.IO.Uring.Params(flags: flags)
            #expect(params.flags.contains(.ioPoll))
            #expect(params.flags.contains(.sqPoll))
            #expect(params.flags.contains(.sqAff))
        }
    }

    extension Kernel.IO.Uring.Params.Test.`Edge Case` {
        @Test func `the largest ring offset fits an Int`() {
            #expect(_ringByteOffset(Memory.Address.Offset(UInt32.max)) == Int(UInt32.max))
        }

        @Test func `a polling thread's processor past 32 bits is the largest, which no machine has`() {
            typealias Thread = Kernel.IO.Uring.Params.Submission.Thread
            func processor(_ id: UInt) -> UInt32 { Thread(cpu: CPU.Logical.ID(_unchecked: .init(id))).cCpu }
            #expect(processor(3) == 3)
            #expect(processor(UInt(UInt32.max)) == .max)
            #expect(processor(UInt(UInt32.max) + 1) == .max)
            #expect(processor(.max) == .max)
        }

        @Test func `a polling thread idles for whole milliseconds within 32 bits`() {
            typealias Thread = Kernel.IO.Uring.Params.Submission.Thread
            #expect(Thread(idle: .zero).cIdle == 0)
            #expect(Thread(idle: .milliseconds(1500)).cIdle == 1500)
            #expect(Thread(idle: .microseconds(1999)).cIdle == 1)
            #expect(Thread(idle: .seconds(-1)).cIdle == 0)
            #expect(Thread(idle: .seconds(Int64.max)).cIdle == .max)
        }
    }

#endif
