#if os(Linux)

    import Glibc
    import ISO_9945_Kernel_Process
    import Linux_Kernel_Process
    import Testing

    @Suite
    struct `Linux.Process.Descriptors Tests` {

        @Test func `four hundred more descriptors are counted, past one read of the directory`() throws {
            let before = Int(bitPattern: try Linux.Process.Descriptors(of: .current).count)
            let copies = (0..<400).map { _ in dup(1) }
            defer { for copy in copies { close(copy) } }
            let after = Int(bitPattern: try Linux.Process.Descriptors(of: .current).count)
            #expect(copies.allSatisfy { $0 >= 0 })
            #expect((390...410).contains(after - before))
        }

        @Test func `a process that is not there is missing`() {
            #expect(throws: Linux.Process.Error.missing) {
                try Linux.Process.Descriptors(of: .init(Int32.max))
            }
        }
    }

#endif
