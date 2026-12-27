import Linux_Kernel_Control_Group
import Testing

enum `Linux.Control.Group.Hierarchy Tests` {}

extension `Linux.Control.Group.Hierarchy Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }

    static let unifiedMembership = "0::/system.slice/docker-4f2a.scope/app\n"

    static let unifiedMounts = """
        22 28 0:21 / /sys rw,nosuid,nodev,noexec,relatime shared:7 - sysfs sysfs rw
        30 22 0:26 / /sys/fs/cgroup rw,nosuid,nodev,noexec,relatime shared:9 - cgroup2 cgroup2 rw,nsdelegate,memory_recursiveprot

        """

    static let legacyMembership = """
        12:pids:/docker/4f2a
        4:cpu,cpuacct:/docker/4f2a/app
        3:cpuset:/docker/4f2a
        1:name=systemd:/docker/4f2a
        0::/docker/4f2a

        """

    static let legacyMounts = """
        431 430 0:30 /docker/4f2a /sys/fs/cgroup/cpu,cpuacct ro,nosuid,nodev,noexec,relatime master:16 - cgroup cgroup rw,cpu,cpuacct
        432 430 0:31 /docker/4f2a /sys/fs/cgroup/cpuset ro,nosuid,nodev,noexec,relatime master:17 - cgroup cgroup rw,cpuset
        433 430 0:32 / /sys/fs/cgroup/unified rw,relatime - cgroup2 cgroup2 rw

        """
}

extension `Linux.Control.Group.Hierarchy Tests`.Test.Unit {
    typealias Group = Linux.Control.Group

    @Test func `a cgroup v2 process looks in its cgroup and each ancestor, nearest first`() throws {
        let hierarchy = Group.Hierarchy(
            controller: "cpu",
            memberships: try Group.Membership.all(parsing: `Linux.Control.Group.Hierarchy Tests`.unifiedMembership),
            mounts: Group.Mount.all(parsing: `Linux.Control.Group.Hierarchy Tests`.unifiedMounts)
        )
        let expected = Group.Hierarchy(
            isUnified: true,
            directories: [
                "/sys/fs/cgroup/system.slice/docker-4f2a.scope/app",
                "/sys/fs/cgroup/system.slice/docker-4f2a.scope",
                "/sys/fs/cgroup/system.slice",
                "/sys/fs/cgroup",
            ]
        )
        #expect(hierarchy == expected)
    }

    @Test func `a cgroup v1 controller is found at its own mount, below the mount's root`() throws {
        let memberships = try Group.Membership.all(parsing: `Linux.Control.Group.Hierarchy Tests`.legacyMembership)
        let mounts = Group.Mount.all(parsing: `Linux.Control.Group.Hierarchy Tests`.legacyMounts)
        #expect(
            Group.Hierarchy(controller: "cpu", memberships: memberships, mounts: mounts)
                == Group.Hierarchy(
                    isUnified: false,
                    directories: ["/sys/fs/cgroup/cpu,cpuacct/app", "/sys/fs/cgroup/cpu,cpuacct"]
                )
        )
        #expect(
            Group.Hierarchy(controller: "cpuset", memberships: memberships, mounts: mounts)
                == Group.Hierarchy(isUnified: false, directories: ["/sys/fs/cgroup/cpuset"])
        )
    }

    @Test func `a membership line gives its hierarchy, controllers and path`() {
        #expect(
            Group.Membership("4:cpu,cpuacct:/docker/4f2a/app")
                == Group.Membership(hierarchy: 4, controllers: ["cpu", "cpuacct"], path: "/docker/4f2a/app")
        )
        #expect(Group.Membership("0::/a:b") == Group.Membership(hierarchy: 0, controllers: [], path: "/a:b"))
    }

    @Test func `only cgroup mounts are kept`() {
        let mounts = Group.Mount.all(parsing: `Linux.Control.Group.Hierarchy Tests`.unifiedMounts)
        #expect(
            mounts == [
                Group.Mount(
                    isUnified: true,
                    controllers: ["rw", "nsdelegate", "memory_recursiveprot"],
                    root: "/",
                    point: "/sys/fs/cgroup"
                )
            ]
        )
    }
}

extension `Linux.Control.Group.Hierarchy Tests`.Test.`Edge Case` {
    typealias Group = Linux.Control.Group

    @Test func `a controller of no hierarchy and no cgroup v2 mount gives nothing`() throws {
        let memberships = try Group.Membership.all(parsing: "3:cpuset:/\n")
        let mounts = Group.Mount.all(parsing: `Linux.Control.Group.Hierarchy Tests`.legacyMounts)
        #expect(Group.Hierarchy(controller: "cpu", memberships: memberships, mounts: mounts) == nil)
    }

    @Test func `a path outside the mount's root looks only at the mount point`() throws {
        let hierarchy = Group.Hierarchy(
            controller: "cpu",
            memberships: try Group.Membership.all(parsing: "0::/../sibling\n"),
            mounts: Group.Mount.all(parsing: `Linux.Control.Group.Hierarchy Tests`.unifiedMounts)
        )
        #expect(hierarchy?.directories == ["/sys/fs/cgroup"])
    }

    @Test func `an escaped space in a mount point is read as a space`() {
        let mount = Group.Mount(#"30 22 0:26 / /mnt/control\040groups rw - cgroup2 cgroup2 rw"#)
        #expect(mount?.point == "/mnt/control groups")
    }

    @Test func `a malformed membership line throws with its number`() {
        #expect(throws: Linux.Process.Error.malformed(line: 2)) {
            try Group.Membership.all(parsing: "0::/\ncpu\n")
        }
    }
}

extension `Linux.Control.Group.Hierarchy Tests`.Test.`Edge Case` {
    @Test func `groups mounted at the root of the file system end in the root`() throws {
        let hierarchy = Group.Hierarchy(
            controller: "cpu",
            memberships: try Group.Membership.all(parsing: "0::/a/b\n"),
            mounts: Group.Mount.all(parsing: "30 22 0:26 / / rw - cgroup2 cgroup2 rw\n")
        )
        #expect(hierarchy?.directories == ["/a/b", "/a", "/"])
    }

    @Test func `a mount point that is no path gives no directory`() throws {
        let hierarchy = Group.Hierarchy(
            controller: "cpu",
            memberships: try Group.Membership.all(parsing: "0::/a\n"),
            mounts: [Group.Mount(isUnified: true, controllers: [], root: "/", point: "/mnt\0")]
        )
        #expect(hierarchy?.directories == [])
    }

    @Test func `a membership whose path holds a zero byte is none`() {
        #expect(Group.Membership("4:cpu:/a\0b") == nil)
    }

    @Test func `a line of no mount, and a mount of another kind, is no cgroup mount`() {
        #expect(Group.Mount("30 22 0:26 /") == nil)
        #expect(Group.Mount("22 28 0:21 / /sys rw - sysfs sysfs rw") == nil)
    }
}
