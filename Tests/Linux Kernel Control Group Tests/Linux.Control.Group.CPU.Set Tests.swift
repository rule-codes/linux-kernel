import ISO_9945_Kernel_Process
import Path
import Testing

@testable import Linux_Kernel_Control_Group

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

extension `Linux.Control.Group.CPU.Set Tests`.Test.`Edge Case` {
    @Test func `a range up to the highest processor is read, and one past it is malformed`() throws {
        let set = try Linux.Control.Group.CPU.Set(parsing: "0-65535")
        #expect(set.processors.count == 65_536)
        for text in ["65536", "0-65536", "0-18446744073709551615"] {
            #expect(throws: Linux.Process.Error.malformed(line: 1)) { try Linux.Control.Group.CPU.Set(parsing: text) }
        }
    }

    @Test func `an empty place in the list names no processor`() throws {
        #expect(try Linux.Control.Group.CPU.Set(parsing: "1,,3,").processors.map { Int($0) }.sorted() == [1, 3])
    }
}

#if os(Linux)

    extension `Linux.Control.Group.CPU.Set Tests`.Test.Unit {
        @Test func `the innermost group that names its processors gives the set`() throws {
            let silent = try Files([:])
            let group = try Files(["cpuset.cpus.effective": "0-1\n", "cpuset.effective_cpus": "7\n"])
            let outer = try Files(["cpuset.cpus.effective": "0-3\n"])
            let directories = [silent.path, group.path, outer.path]
            let unified = try Linux.Control.Group.CPU.Set(in: .init(isUnified: true, directories: directories))
            #expect(unified?.processors.map { Int($0) }.sorted() == [0, 1])
            let legacy = try Linux.Control.Group.CPU.Set(in: .init(isUnified: false, directories: directories))
            #expect(legacy?.processors.map { Int($0) } == [7])
        }
    }

    extension `Linux.Control.Group.CPU.Set Tests`.Test.`Edge Case` {
        @Test func `a process in no group, or in groups that name none, has no set`() throws {
            #expect(try Linux.Control.Group.CPU.Set(in: nil) == nil)
            let silent = try Files([:])
            #expect(try Linux.Control.Group.CPU.Set(in: .init(isUnified: true, directories: [silent.path])) == nil)
        }
    }

#endif
