#if os(Linux)

    import Cardinal
    import Glibc
    import Linux_Kernel
    import Linux_Kernel_Memory_Standard
    import Testing

    enum `Linux.Kernel.Memory.Allocation.Statistics Tests` {}

    extension `Linux.Kernel.Memory.Allocation.Statistics Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
        }
    }

    extension `Linux.Kernel.Memory.Allocation.Statistics Tests`.Test.Unit {
        @Test
        func `start counts malloc and free from zero, with the sizes requested`() {
            Linux.Kernel.Memory.Allocation.Statistics.startTracking()
            unsafe free(keep(malloc(100)))
            let statistics = Linux.Kernel.Memory.Allocation.Statistics.stopTracking()
            #expect(statistics.allocations == 1)
            #expect(statistics.deallocations == 1)
            #expect(statistics.bytesAllocated == 100)
        }

        @Test
        func `a capture before the stop gives what was counted so far`() {
            Linux.Kernel.Memory.Allocation.Statistics.startTracking()
            unsafe free(keep(malloc(64)))
            let statistics = Linux.Kernel.Memory.Allocation.Statistics.capture()
            #expect(statistics.allocations == 1)
            #expect(statistics.bytesAllocated == 64)
        }

        @Test
        func `nothing is counted after stop`() {
            Linux.Kernel.Memory.Allocation.Statistics.startTracking()
            let stopped = Linux.Kernel.Memory.Allocation.Statistics.stopTracking()
            unsafe free(keep(malloc(32)))
            let statistics = Linux.Kernel.Memory.Allocation.Statistics.capture()
            #expect(statistics == stopped)
            Linux.Kernel.Memory.Allocation.Statistics.startTracking()
        }

        @Test
        func `reset sets the statistics to zero`() {
            unsafe free(keep(malloc(8)))
            Linux.Kernel.Memory.Allocation.Statistics.resetTracking()
            let statistics = Linux.Kernel.Memory.Allocation.Statistics.capture()
            #expect(statistics == .init())
        }

        @Test
        func `reset after stop reads zero until the next start`() {
            Linux.Kernel.Memory.Allocation.Statistics.startTracking()
            unsafe free(keep(malloc(8)))
            _ = Linux.Kernel.Memory.Allocation.Statistics.stopTracking()
            Linux.Kernel.Memory.Allocation.Statistics.resetTracking()
            unsafe free(keep(malloc(8)))
            let statistics = Linux.Kernel.Memory.Allocation.Statistics.capture()
            #expect(statistics == .init())
            Linux.Kernel.Memory.Allocation.Statistics.startTracking()
        }
    }

#endif
