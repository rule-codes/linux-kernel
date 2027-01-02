#if os(Linux)

    import Linux_Kernel
    import Testing

    @Suite struct `Linux.Kernel.Memory.Allocation Tests` {

        @Test
        func `a collect leaves the memory in use as it was`() {
            let held = Array(repeating: 7, count: 100_000)

            Linux.Kernel.Memory.Allocation.collect()

            #expect(held.allSatisfy { $0 == 7 })
        }
    }
#endif
