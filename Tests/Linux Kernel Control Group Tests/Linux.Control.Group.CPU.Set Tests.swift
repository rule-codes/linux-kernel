import ISO_9945_Kernel_Process
import Linux_Kernel_Control_Group
import Testing

enum `Linux.Control.Group.CPU.Set Tests` {}

extension `Linux.Control.Group.CPU.Set Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `Linux.Control.Group.CPU.Set Tests`.Test.Unit {
    @Test func `a cpuset list expands its ranges`() throws {
        let set = try Linux.Control.Group.CPU.Set(parsing: "0-3,8,10-11\n")
        #expect(set.processors.map { Int($0) }.sorted() == [0, 1, 2, 3, 8, 10, 11])
    }

    @Test func `a single processor is a set of one`() throws {
        #expect(try Linux.Control.Group.CPU.Set(parsing: "5\n").processors.map { Int($0) } == [5])
    }
}

extension `Linux.Control.Group.CPU.Set Tests`.Test.`Edge Case` {
    @Test func `an empty cpuset file is the empty set`() throws {
        #expect(try Linux.Control.Group.CPU.Set(parsing: "\n").processors.isEmpty)
        #expect(try Linux.Control.Group.CPU.Set(parsing: "").processors.isEmpty)
    }

    @Test(arguments: ["a", "3-1", "1-2-3", "-4", "4-", "0-3;8", "0x2"])
    func `a list of another form is malformed`(text: String) {
        #expect(throws: Linux.Process.Error.malformed(line: 1)) {
            try Linux.Control.Group.CPU.Set(parsing: text)
        }
    }
}

#if os(Linux)

    extension `Linux.Control.Group.CPU.Set Tests`.Test.Unit {
        @Test func `the cpuset of the current process is none or holds a processor`() throws {
            if let set = try Linux.Control.Group.CPU.Set(of: .current) {
                #expect(!set.processors.isEmpty)
            }
        }
    }

#endif
