#if os(Linux)
    import Linux_Kernel
    import Testing

    @Suite struct `Linux.Kernel.Event.Poll Tests` {
        @Test func `the timeout is minus one without a duration and whole milliseconds with one`() {
            #expect(Linux.Kernel.Event.Poll.milliseconds(nil) == -1)
            #expect(Linux.Kernel.Event.Poll.milliseconds(.seconds(1)) == 1000)
        }

        @Test func `the timeout saturates at the limits of the duration`() {
            #expect(Linux.Kernel.Event.Poll.milliseconds(.seconds(Int64.max)) == Int32.max)
            #expect(Linux.Kernel.Event.Poll.milliseconds(.seconds(Int64.min)) == Int32.min)
            #expect(Linux.Kernel.Event.Poll.milliseconds(Swift.Duration(attoseconds: .max)) == Int32.max)
            #expect(Linux.Kernel.Event.Poll.milliseconds(Swift.Duration(attoseconds: .min)) == Int32.min)
        }
    }
#endif
