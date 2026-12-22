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
        @Test(.timeLimit(.minutes(1))) func `a ring offset fits an Int or traps`() async {
            #expect(_ringByteOffset(Memory.Address.Offset(UInt32.max)) == Int(UInt32.max))
            await #expect(processExitsWith: .failure) {
                _ = _ringByteOffset(.init(_unchecked: .positive(.init(Cardinal(UInt.max)))))
            }
        }

        @Test(.timeLimit(.minutes(1))) func `a polling thread's processor fits 32 bits or traps`() async {
            typealias Thread = Kernel.IO.Uring.Params.Submission.Thread
            #expect(Thread(cpu: CPU.Logical.ID(_unchecked: .init(UInt(UInt32.max)))).cCpu == .max)
            await #expect(processExitsWith: .failure) {
                _ =
                    Linux.Kernel.IO.Uring.Params.Submission.Thread(
                        cpu: CPU.Logical.ID(_unchecked: .init(UInt(UInt32.max) + 1))
                    ).cCpu
            }
        }
    }

#endif
