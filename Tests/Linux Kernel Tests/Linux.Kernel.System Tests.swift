#if os(Linux)

    import ISO_9945_Kernel_System
    import Testing

    @testable import Linux_Kernel

    @Suite
    struct `System Tests` {
        @Test
        func `core count is at least one and at most the logical count`() {
            let cores = Int(CPU.Core.count)
            #expect(cores >= 1)
            #expect(cores <= Int(CPU.Logical.count))
        }

        @Test
        func `capacity exceeds one mebibyte`() {
            #expect(Int(Memory.Physical.capacity) > 1024 * 1024)
        }

        @Test
        func `NUMA nodes each hold processors`() {
            if case .nonUniform(let nodes) = CPU.NUMA.state {
                for node in nodes {
                    #expect(!node.processors.isEmpty)
                }
            }
        }

        @Test
        func `the CPU list format expands ranges`() {
            var listed: [Int] = []
            Linux.Kernel.Sysfs.Line(" 0-3,8,10-11\n").forEachListed { listed.append($0) }
            #expect(listed == [0, 1, 2, 3, 8, 10, 11])
        }
    }

#endif
