import ISO_9945_Kernel_File
import ISO_9945_Kernel_Process
import Path
import Standard_Library_Extensions_Test_Support
import Testing

@testable import Linux_Kernel_Process

enum `Linux.Mount Tests` {}

extension `Linux.Mount Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `Linux.Mount Tests`.Test.Unit {
    typealias Mount = Linux.Mount

    @Test func `a line gives every field`() throws {
        let mount = try #require(
            Mount("72 61 259:3 /data /srv/data rw,nosuid,noatime shared:31 master:4 - ext4 /dev/nvme0n1p3 rw,errors=remount-ro")
        )
        let expected = Mount(
            id: 72,
            parent: 61,
            device: .init(major: 259, minor: 3),
            root: "/data",
            point: "/srv/data",
            options: ["rw", "nosuid", "noatime"],
            tags: ["shared:31", "master:4"],
            kind: "ext4",
            source: "/dev/nvme0n1p3",
            superblock: ["rw", "errors=remount-ro"]
        )
        #expect(mount == expected)
        #expect(!mount.isReadOnly)
    }

    @Test(arguments: [("", 0), ("shared:1 ", 1), ("shared:1 master:2 propagate_from:3 ", 3)])
    func `a line has any number of optional fields`(fields: Swift::String, count: Int) throws {
        let mount = try #require(Mount("5 1 0:4 / /run rw \(fields)- tmpfs tmpfs rw"))
        #expect(mount.tags.count == count)
        #expect(mount.kind == "tmpfs")
    }

    @Test func `a mount is read-only by its own option or by its file system's`() throws {
        #expect(try #require(Mount("5 1 0:4 / /a ro - ext4 /dev/sda rw")).isReadOnly)
        #expect(try #require(Mount("5 1 0:4 / /a rw - ext4 /dev/sda ro")).isReadOnly)
    }

    @Test func `a table keeps the order of the text and finds a mount by its number`() throws {
        let table = try Mount.Table(parsing: "9 1 0:4 / / rw - ext4 /dev/sda rw\n3 9 0:5 / /proc rw - proc proc rw\n")
        #expect(table.mounts.map(\.id) == [9, 3])
        #expect(table[id: 3]?.point == "/proc")
        #expect(table[id: 4] == nil)
    }
}

extension `Linux.Mount Tests`.Test.`Edge Case` {
    typealias Mount = Linux.Mount

    @Test func `an escaped space, tab, newline or backslash is read as itself`() throws {
        let mount = try #require(Mount(#"5 1 0:4 /a\134b /mnt/my\040disk rw - fuse.sshfs me@host:/my\040files rw"#))
        #expect(mount.root.string == #"/a\b"#)
        #expect(mount.point.string == "/mnt/my disk")
        #expect(mount.source == "me@host:/my files")
        #expect(try #require(Mount(#"5 1 0:4 / /a\011b\012c rw - ext4 /dev/sda rw"#)).point.string == "/a\tb\nc")
    }

    @Test func `a backslash without three octal digits stays`() throws {
        #expect(try #require(Mount(#"5 1 0:4 / /a\09 rw - ext4 /dev/sda rw"#)).point.string == #"/a\09"#)
    }

    @Test func `an empty source moves no other field`() throws {
        let mount = try #require(Mount("5 1 0:4 / /a rw - tmpfs  rw,size=4k"))
        #expect(mount.source.isEmpty)
        #expect(mount.superblock == ["rw", "size=4k"])
    }

    @Test(arguments: [
        "", "5", "5 1 0:4 / /a rw shared:1 ext4 /dev/sda rw", "5 1 0:4 / /a rw -", "5 1 0:4 / /a rw - ext4 /dev/sda",
        "x 1 0:4 / /a rw - ext4 /dev/sda rw", "5 1 04 / /a rw - ext4 /dev/sda rw", #"5 1 0:4 / /a\000 rw - ext4 /dev/sda rw"#,
    ])
    func `a line of another form is no mount`(line: Swift::String) {
        #expect(Mount(line) == nil)
    }

    @Test func `a table with a malformed line throws its number`() {
        #expect(throws: Linux.Process.Error.malformed(line: 2)) {
            try Mount.Table(parsing: "9 1 0:4 / / rw - ext4 /dev/sda rw\n9 1 0:4 / / rw ext4 /dev/sda rw\n")
        }
    }
}

#if os(Linux)
    import ISO_9945_C_Library
    @_spi(Syscall) import ISO_9945
    import Linux_Kernel

    extension `Linux.Mount Tests`.Test.Unit {
        @Test(arguments: ["/", "/proc", "/proc/self/stat"])
        func `a path lies on the mount whose device it has`(name: Swift::String) throws {
            let table = try Linux.Mount.Table(of: .current)
            let path = try Path(validating: name)
            let mount = try #require(try table.mount(containing: path.view))
            var status = ISO_9945_C_Library.stat()
            try #require(unsafe stat(name, &status) == 0)
            #expect(mount.device.rawValue == UInt64(status.st_dev))
            #expect(mount.point == (name == "/" ? "/" : "/proc"))
            #expect((mount.kind == "proc") == (name != "/"))
        }

        @Test(.hang) func `a descriptor lies on the mount its path lies on`() throws {
            let table = try Linux.Mount.Table(of: .current)
            let raw = unsafe open("/proc/self/stat", O_RDONLY | O_CLOEXEC)
            try #require(raw >= 0)
            let descriptor = ISO.`9945`.Kernel.Descriptor(_rawValue: raw)
            let mount = try table.mount(containing: descriptor)
            let path: Path = "/proc"
            #expect(mount != nil)
            #expect(try mount == table.mount(containing: path.view))
        }
    }

    extension `Linux.Mount Tests`.Test.`Edge Case` {
        @Test func `a path that is not there and a process that is not there are refused`() throws {
            let table = Linux.Mount.Table()
            let missing: Path = "/nowhere/file"
            #expect(throws: Linux.Kernel.File.Statx.Error.notFound) { try table.mount(containing: missing.view) }
            #expect(throws: Linux.Process.Error.missing) { try Linux.Mount.Table(of: .init(rawValue: 0x7FFF_FFF0)) }
        }

        @Test func `a path on a mount the table does not hold has none`() throws {
            let root: Path = "/"
            #expect(try Linux.Mount.Table().mount(containing: root.view) == nil)
        }
    }
#endif

extension `Linux.Mount Tests`.Test.`Edge Case` {
    @Test func `an empty line of a table is no mount, and counts as a line`() throws {
        let line = "9 1 0:4 / / rw - ext4 /dev/sda rw"
        #expect(try Mount.Table(parsing: "\n\(line)\n\n\(line)").mounts.count == 2)
        #expect(throws: Linux.Process.Error.malformed(line: 3)) { try Mount.Table(parsing: "\n\(line)\nx\n") }
    }

    #if os(Linux)
        @Test func `a file whose mount the kernel does not name has none`() throws {
            let table = try Mount.Table(parsing: "0 1 0:4 / / rw - ext4 /dev/sda rw")
            #expect(table.mounts.count == 1)
            #expect(table[Linux.Kernel.File.Statx()] == nil)
        }
    #endif
}
