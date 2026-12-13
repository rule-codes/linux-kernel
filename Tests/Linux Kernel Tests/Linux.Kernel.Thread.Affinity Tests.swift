#if os(Linux)

    import Linux_Kernel
    import Testing

    enum `Linux.Kernel.Thread.Affinity Tests` {}

    extension `Linux.Kernel.Thread.Affinity Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
        }
    }

    extension `Linux.Kernel.Thread.Affinity Tests`.Test.Unit {
        typealias Affinity = Linux.Kernel.Thread.Affinity

        @Test func `the calling thread may run on at least one processor`() throws {
            #expect(try Affinity.cores().isEmpty == false)
        }

        @Test func `a thread pinned to one processor reads that processor`() throws {
            let before = try Affinity.cores()
            let pinned = try #require(before.min())
            try Affinity.setMask(cores: [pinned])
            let read = try Affinity.cores()
            try Affinity.setMask(cores: before)
            #expect(read == [pinned])
        }
    }

#endif
