import ISO_9945_Kernel_Thread
import Linux_Kernel
import Testing

extension Linux.Kernel.Thread.Name {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension Linux.Kernel.Thread.Name.Test.Unit {
    @Test func `capacity is 15 bytes`() {
        #expect(Linux.Kernel.Thread.Name.capacity == 15)
    }

    @Test func `name keeps its bytes`() throws {
        let name = try Linux.Kernel.Thread.Name("worker")
        #expect(name.count == 6)
        #expect(name.description == "worker")
        #expect(name.bytes == Array("worker".utf8))
    }

    @Test func `names are equal when their bytes are`() throws {
        let name = try Linux.Kernel.Thread.Name("worker")
        let names = try Set(["worker", "workes", "work", ""].map { try Linux.Kernel.Thread.Name($0) })
        #expect(names.count == 4)
        #expect(names.contains(name))
        #expect(try name != Linux.Kernel.Thread.Name("worker-2"))
    }

    #if os(Linux)
        @Test func `set then get returns the name`() throws {
            let previous = try Linux.Kernel.Thread.Name.current()
            defer { try? Linux.Kernel.Thread.Name.set(previous) }
            let name = try Linux.Kernel.Thread.Name("rule-codes-test")
            try Linux.Kernel.Thread.Name.set(name)
            #expect(try Linux.Kernel.Thread.Name.current() == name)
        }

        @Test func `the name of a thread is read by its identity`() throws {
            let previous = try Linux.Kernel.Thread.Name.current()
            defer { try? Linux.Kernel.Thread.Name.set(previous) }
            let name = try Linux.Kernel.Thread.Name("identity-test")
            try Linux.Kernel.Thread.Name.set(name)
            #expect(try Linux.Kernel.Thread.Name(of: .current) == name)
        }
    #endif
}

extension Linux.Kernel.Thread.Name.Test.`Edge Case` {
    @Test func `15 bytes is accepted`() throws {
        let name = try Linux.Kernel.Thread.Name("123456789012345")
        #expect(name.count == 15)
        #expect(name.description == "123456789012345")
    }

    @Test func `16 bytes is refused`() {
        #expect(throws: Linux.Kernel.Thread.Name.Error.length(16)) {
            try Linux.Kernel.Thread.Name("1234567890123456")
        }
    }

    @Test func `NUL byte is refused`() {
        #expect(throws: Linux.Kernel.Thread.Name.Error.terminator(at: 1)) {
            try Linux.Kernel.Thread.Name([0x61, 0x00, 0x62])
        }
    }

    @Test func `empty name is accepted`() throws {
        #expect(try Linux.Kernel.Thread.Name("").count == 0)
    }
}
