import ISO_9945_Kernel_Process
import Path
import Testing

@testable import Linux_Kernel_Control_Group

enum `Linux.Control.Group.CPU.Quota Tests` {}

extension `Linux.Control.Group.CPU.Quota Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `Linux.Control.Group.CPU.Quota Tests`.Test.Unit {
    typealias Quota = Linux.Control.Group.CPU.Quota

    @Test func `cpu.max with a quota gives its runtime and period`() throws {
        let quota = try Quota(maximum: "150000 100000\n")
        #expect(quota == Quota(runtime: .microseconds(150_000), period: .microseconds(100_000)))
    }

    @Test func `cpu.max of max is no quota`() throws {
        #expect(try Quota(maximum: "max 100000\n") == nil)
    }

    @Test func `cpu.cfs_quota_us and cpu.cfs_period_us give the runtime and period`() throws {
        let quota = try Quota(quota: "50000\n", period: "100000\n")
        #expect(quota == Quota(runtime: .milliseconds(50), period: .milliseconds(100)))
    }

    @Test func `cpu.cfs_quota_us of -1 is no quota`() throws {
        #expect(try Quota(quota: "-1\n", period: "100000\n") == nil)
    }
}

extension `Linux.Control.Group.CPU.Quota Tests`.Test.`Edge Case` {
    typealias Quota = Linux.Control.Group.CPU.Quota

    @Test(arguments: ["", "max", "100000", "max 0", "0 100000", "-1 100000", "fast 100000", "max 100000 7"])
    func `cpu.max text of another form is malformed`(text: String) {
        #expect(throws: Linux.Process.Error.malformed(line: 1)) {
            try Quota(maximum: text)
        }
    }

    @Test(arguments: [("", "100000"), ("0", "100000"), ("50000", "0"), ("50000", ""), ("-1", "-1"), ("x", "100000")])
    func `cfs text of another form is malformed`(quota: String, period: String) {
        #expect(throws: Linux.Process.Error.malformed(line: 1)) {
            try Quota(quota: quota, period: period)
        }
    }
}

#if os(Linux)

    extension `Linux.Control.Group.CPU.Quota Tests`.Test.Unit {
        @Test func `the quota of the current process is none or has a runtime and a period`() throws {
            if let quota = try Quota(of: .current) {
                #expect(quota.runtime > .zero)
                #expect(quota.period > .zero)
            }
        }
    }

    extension `Linux.Control.Group.CPU.Quota Tests`.Test.`Edge Case` {
        @Test func `a process that does not exist is missing`() {
            #expect(throws: Linux.Process.Error.missing) {
                try Quota(of: .init(rawValue: 0x7FFF_FFF0))
            }
        }
    }

#endif

#if os(Linux)

    extension `Linux.Control.Group.CPU.Quota Tests`.Test.Unit {
        @Test func `the smallest share of the groups above a process is its quota`() throws {
            let inner = try Files(["cpu.max": "300000 100000\n"])
            let middle = try Files(["cpu.max": "50000 100000\n"])
            let outer = try Files(["cpu.max": "200000 100000\n"])
            let root = try Files([:])
            let quota = try Quota(in: .init(isUnified: true, directories: [inner.path, middle.path, outer.path, root.path]))
            #expect(quota == Quota(runtime: .milliseconds(50), period: .milliseconds(100)))
        }

        @Test func `of two groups with one share the innermost gives the quota`() throws {
            let inner = try Files(["cpu.max": "100000 100000\n"])
            let outer = try Files(["cpu.max": "50000 50000\n"])
            let quota = try Quota(in: .init(isUnified: true, directories: [inner.path, outer.path]))
            #expect(quota?.period == .milliseconds(100))
        }

        @Test func `a cgroup v1 group gives its quota from two files`() throws {
            let group = try Files(["cpu.cfs_quota_us": "50000\n", "cpu.cfs_period_us": "100000\n"])
            let quota = try Quota(in: .init(isUnified: false, directories: [group.path]))
            #expect(quota == Quota(runtime: .milliseconds(50), period: .milliseconds(100)))
        }
    }

    extension `Linux.Control.Group.CPU.Quota Tests`.Test.`Edge Case` {
        @Test func `a process in no group, or in groups without a limit, has no quota`() throws {
            #expect(try Quota(in: nil) == nil)
            let unlimited = try Files(["cpu.max": "max 100000\n"])
            let half = try Files(["cpu.cfs_quota_us": "50000\n"])
            #expect(try Quota(in: .init(isUnified: true, directories: [unlimited.path])) == nil)
            #expect(try Quota(in: .init(isUnified: false, directories: [half.path])) == nil)
        }

        @Test func `a malformed file throws, and a name no file can have is no file`() throws {
            let broken = try Files(["cpu.max": "fast\n"])
            #expect(throws: Linux.Process.Error.malformed(line: 1)) {
                try Quota(in: .init(isUnified: true, directories: [broken.path]))
            }
            #expect(try Linux.Control.Group.text(at: broken.path, suffix: "/cpu\0.max") == nil)
        }
    }

#endif
