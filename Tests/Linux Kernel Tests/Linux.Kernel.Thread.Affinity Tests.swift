#if os(Linux)

    import Error
    import ISO_9945_C_Library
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

        @Test(arguments: [-1, 1024, Int.min, Int.max])
        func `a processor outside the mask is refused`(core: Int) {
            #expect(throws: Affinity.Error.platform(.posix(EINVAL))) { try Affinity.setMask(cores: [core]) }
        }

        @Test func `a processor the machine lacks is ignored beside one it has`() throws {
            let before = try Affinity.cores()
            let pinned = try #require(before.min())
            try #require(before.contains(1023) == false)
            try Affinity.setMask(cores: [pinned, 1023])
            let read = try Affinity.cores()
            try Affinity.setMask(cores: before)
            #expect(read == [pinned])
        }

        @Test func `a thread that does not exist has no processors`() {
            #expect(throws: Affinity.Error.platform(.posix(ESRCH))) { try Affinity.cores(tid: .max) }
            #expect(throws: Affinity.Error.platform(.posix(ESRCH))) { try Affinity.setMask(tid: .max, cores: [0]) }
        }
    }

#endif
