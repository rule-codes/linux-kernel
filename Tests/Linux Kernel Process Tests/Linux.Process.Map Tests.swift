import Error
import ISO_9945_Kernel_File
import ISO_9945_Kernel_Process
import Path
import Standard_Library_Extensions_Test_Support
import Testing

@testable import Linux_Kernel_Process

#if os(Linux)
    import Glibc
#endif

enum `Linux.Process.Map Tests` {}

extension `Linux.Process.Map Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }

    static let manual = """
        00400000-00452000 r-xp 00000000 08:02 173521      /usr/bin/dbus-daemon
        00651000-00652000 r--p 00051000 08:02 173521      /usr/bin/dbus-daemon
        00652000-00655000 rw-p 00052000 08:02 173521      /usr/bin/dbus-daemon
        00e03000-00e24000 rw-p 00000000 00:00 0           [heap]
        00e24000-011f7000 rw-p 00000000 00:00 0           [heap]
        35b1800000-35b1820000 r-xp 00000000 08:02 135522  /usr/lib64/ld-2.15.so
        35b1a1f000-35b1a20000 r--p 0001f000 08:02 135522  /usr/lib64/ld-2.15.so
        35b1a20000-35b1a21000 rw-p 00020000 08:02 135522  /usr/lib64/ld-2.15.so
        35b1a21000-35b1a22000 rw-p 00000000 00:00 0
        35b1c00000-35b1dac000 r-xp 00000000 08:02 135870  /usr/lib64/libc-2.15.so
        35b1dac000-35b1fac000 ---p 001ac000 08:02 135870  /usr/lib64/libc-2.15.so
        35b1fac000-35b1fb0000 r--p 001ac000 08:02 135870  /usr/lib64/libc-2.15.so
        35b1fb0000-35b1fb2000 rw-p 001b0000 08:02 135870  /usr/lib64/libc-2.15.so
        f2c6ff8c000-7f2c7078c000 rw-p 00000000 00:00 0    [stack:986]
        7fffb2c0d000-7fffb2c2e000 rw-p 00000000 00:00 0   [stack]
        7fffb2d48000-7fffb2d49000 r-xp 00000000 00:00 0   [vdso]

        """
}

extension `Linux.Process.Map Tests`.Test.Unit {
    typealias Mapping = Linux.Process.Mapping

    @Test func `the proc(5) example parses to one mapping per line`() throws {
        let map = try Linux.Process.Map(parsing: `Linux.Process.Map Tests`.manual)
        #expect(map.mappings.count == 16)
    }

    @Test func `a file mapping gives every field`() throws {
        let map = try Linux.Process.Map(parsing: `Linux.Process.Map Tests`.manual)
        let expected = Mapping(
            range: 0x0065_1000..<0x0065_2000,
            permissions: .init(read: true, write: false, execute: false, isShared: false),
            offset: 0x51000,
            device: .init(major: 8, minor: 2),
            inode: 173521,
            backing: .file(try Path(validating: "/usr/bin/dbus-daemon"))
        )
        #expect(map.mappings[1] == expected)
        #expect(map.mappings[1].size == 0x1000)
        #expect(!map.mappings[1].isAnonymous)
    }

    @Test func `permissions read each letter`() throws {
        let map = try Linux.Process.Map(parsing: `Linux.Process.Map Tests`.manual)
        #expect(map.mappings[0].permissions.description == "r-xp")
        #expect(map.mappings[2].permissions.description == "rw-p")
        #expect(map.mappings[10].permissions.isNone)
        #expect(!map.mappings[0].permissions.isNone)

        let shared = try #require(Mapping("7f0000000000-7f0000001000 rw-s 00000000 00:01 1027  /dev/zero"))
        #expect(shared.permissions.isShared)
        #expect(shared.permissions.description == "rw-s")
    }

    @Test func `device numbers are hexadecimal`() throws {
        let mapping = try #require(Mapping("00400000-00452000 r-xp 00000000 fd:1a 173521 /bin/true"))
        #expect(mapping.device == .init(major: 0xfd, minor: 0x1a))
    }

    @Test func `the mappings keep the order of the text`() throws {
        let map = try Linux.Process.Map(parsing: `Linux.Process.Map Tests`.manual)
        #expect(map.mappings.first?.range.lowerBound == 0x0040_0000)
        #expect(map.mappings.last?.backing == .region(.vdso))
    }
}

extension `Linux.Process.Map Tests`.Test.Unit {
    @Test func `each part of a line reads from its own text`() throws {
        #expect(Mapping.Permissions("rw-s") == .init(read: true, write: true, execute: false, isShared: true))
        #expect(Mapping.Permissions("rw-") == nil)
        #expect(Mapping.Device("fd:1a") == .init(major: 0xfd, minor: 0x1a))
        #expect(Mapping.Device("fd") == nil)
        #expect(Mapping.Backing("/bin/a (deleted)") == .deleted(try Path(validating: "/bin/a")))
        #expect(Mapping.Backing("") == nil)
        #expect(Mapping.Backing("[heap]") == .region(.heap))
        #expect(Mapping.Backing.Region("[anon:rule]") == .anonymous(name: "rule"))
    }
}

extension `Linux.Process.Map Tests`.Test.Unit {
    @Test(arguments: [
        (Error::Error.Code.EACCES, Linux.Process.Error.forbidden),
        (.EPERM, .forbidden),
        (.ENOENT, .missing),
        (.EIO, .platform(Error::Error(code: .EIO))),
    ])
    func `a code of the kernel says whether the process may be read, or is there`(
        code: Error::Error.Code,
        error: Linux.Process.Error
    ) {
        #expect(Linux.Process.Error(code: code) == error)
    }
}

extension `Linux.Process.Map Tests`.Test.`Edge Case` {
    typealias Mapping = Linux.Process.Mapping

    @Test func `a deleted file keeps its path without the suffix`() throws {
        let mapping = try #require(Mapping("00400000-00452000 r-xp 00000000 08:02 1 /usr/lib/a.so (deleted)"))
        #expect(mapping.backing == .deleted(try Path(validating: "/usr/lib/a.so")))
    }

    @Test func `a number past its width is no mapping`() {
        #expect(Mapping("10000000000000000-10000000000000001 r-xp 00000000 08:02 1") == nil)
        #expect(Mapping("00400000-00452000 r-xp 00000000 08:100000000 1") == nil)
        #expect(Mapping("00400000-00452000 r-xp 00000000 08:0g 1") == nil)
    }

    @Test func `a line with no path has a nil path and is anonymous`() throws {
        let map = try Linux.Process.Map(parsing: `Linux.Process.Map Tests`.manual)
        #expect(map.mappings[8].backing == nil)
        #expect(map.mappings[8].isAnonymous)
        #expect(map.mappings[8].inode == 0)
    }

    @Test func `blanks after the inode with no path give a nil path`() throws {
        let mapping = try #require(Mapping("35b1a21000-35b1a22000 rw-p 00000000 00:00 0           "))
        #expect(mapping.backing == nil)
    }

    @Test func `a path with spaces is kept whole`() throws {
        let mapping = try #require(
            Mapping("7f1000000000-7f1000001000 r--p 00000000 08:02 4242   /home/a user/My  Library/lib one.so ")
        )
        #expect(mapping.backing == .file(try Path(validating: "/home/a user/My  Library/lib one.so ")))
    }

    @Test func `[stack] is the path of the main thread's stack`() throws {
        let map = try Linux.Process.Map(parsing: `Linux.Process.Map Tests`.manual)
        #expect(map.mappings[14].backing == .region(.stack))
        #expect(map.mappings[14].range == 0x7fff_b2c0_d000..<0x7fff_b2c2_e000)
        #expect(!map.mappings[14].isAnonymous)
        #expect(map.mappings[13].backing == .region(.other("[stack:986]")))
    }

    @Test func `[heap] is the path of the heap`() throws {
        let map = try Linux.Process.Map(parsing: `Linux.Process.Map Tests`.manual)
        #expect(map.mappings[3].backing == .region(.heap))
        #expect(map.mappings[3].inode == 0)
        #expect(!map.mappings[3].isAnonymous)
    }

    @Test func `the (deleted) suffix stays in the path`() throws {
        let mapping = try #require(
            Mapping("7f2000000000-7f2000002000 r-xp 00000000 08:02 99  /tmp/old build/tool (deleted)")
        )
        #expect(mapping.backing == .deleted(try Path(validating: "/tmp/old build/tool")))
        #expect(mapping.inode == 99)
    }

    @Test func `an [anon:name] mapping is anonymous`() throws {
        let mapping = try #require(Mapping("7f3000000000-7f3000002000 rw-p 00000000 00:00 0  [anon:glibc: pthread stack: 12]"))
        #expect(mapping.backing == .region(.anonymous(name: "glibc: pthread stack: 12")))
        #expect(mapping.isAnonymous)
    }

    @Test func `empty text gives no mappings`() throws {
        #expect(try Linux.Process.Map(parsing: "").mappings.isEmpty)
    }

    @Test func `a malformed line throws with its number`() {
        let text = """
            00400000-00452000 r-xp 00000000 08:02 173521      /usr/bin/dbus-daemon
            address           perms offset  dev   inode       pathname
            """
        #expect(throws: Linux.Process.Error.malformed(line: 2)) {
            try Linux.Process.Map(parsing: text)
        }
    }

    @Test(arguments: [
        "00400000 r-xp 00000000 08:02 173521 /bin/true",
        "00400000-zz452000 r-xp 00000000 08:02 173521 /bin/true",
        "00452000-00400000 r-xp 00000000 08:02 173521 /bin/true",
        "00400000-00452000 r-x 00000000 08:02 173521 /bin/true",
        "00400000-00452000 rqxp 00000000 08:02 173521 /bin/true",
        "00400000-00452000 r-xp 00000000 0802 173521 /bin/true",
        "00400000-00452000 r-xp 00000000 08:02 0x1f /bin/true",
        "00400000-00452000 r-xp 00000000 08:02",
    ])
    func `a line with a bad field is not a mapping`(line: String) {
        #expect(Mapping(line) == nil)
    }
}

#if os(Linux)

    extension `Linux.Process.Map Tests`.Test.Unit {
        @Test func `the map of the current process has its main stack`() throws {
            let map = try Linux.Process.Map(of: .current)
            #expect(map.mappings.contains { $0.backing == .region(.stack) && $0.permissions.read && $0.permissions.write })
            #expect(map.mappings == map.mappings.sorted { $0.range.lowerBound < $1.range.lowerBound })
        }

        @Test(.hang, arguments: [0, 16383, 16384, 16385, 100_000])
        func `a text of any length is read whole`(length: Int) throws {
            let name = "/tmp/linux-kernel-text-\(getpid())-\(length)"
            let bytes = (0..<length).map { UInt8(ascii: "a") + UInt8($0 % 26) }
            let file = unsafe try #require(fopen(name, "w"))
            unsafe fwrite(bytes, 1, length, file)
            unsafe fclose(file)
            defer { unsafe unlink(name) }
            #expect(try Linux.Process.text(at: Path(validating: name)) == String(decoding: bytes, as: UTF8.self))
        }

        @Test func `the reader reads the current process's own bytes`() throws {
            let bytes: [UInt8] = [1, 2, 3, 4, 5, 6, 7, 8]
            let reader = try Linux.Process.Memory(of: .current)
            var copy = [UInt8](repeating: 0, count: 8)
            let count = try bytes.withUnsafeBytes { source in
                try copy.withUnsafeMutableBytes { target in
                    try unsafe reader.read(at: UInt(bitPattern: source.baseAddress), into: target)
                }
            }
            #expect(count == 8)
            #expect(copy == bytes)
        }

        @Test func `the reader reads nothing where nothing is mapped`() throws {
            let reader = try Linux.Process.Memory(of: .current)
            var copy = [UInt8](repeating: 0, count: 8)
            let count = try copy.withUnsafeMutableBytes { target in
                try unsafe reader.read(at: 8, into: target)
            }
            #expect(count == 0)
        }
    }

#endif

extension `Linux.Process.Map Tests`.Test.`Edge Case` {
    @Test func `an empty line is no mapping, and counts as a line`() throws {
        let line = "00400000-00452000 r-xp 00000000 08:02 1 /bin/true"
        #expect(try Linux.Process.Map(parsing: "\n\(line)\n\n\(line)").mappings.count == 2)
        #expect(throws: Linux.Process.Error.malformed(line: 3)) { try Linux.Process.Map(parsing: "\n\(line)\nx") }
    }

    @Test func `a line of blanks and a path with a control byte are no mapping`() {
        #expect(Mapping("   ") == nil)
        #expect(Mapping("00400000-00452000 r-xp 00000000 08:02 1 /bin/\u{7F}true") == nil)
        #expect(Mapping("00400000-00452000 r-xq 00000000 08:02 1") == nil)
    }

    @Test func `a mapping of the whole address space has its size`() throws {
        let mapping = try #require(Mapping("0-ffffffffffffffff --xs 00000000 08:02 1"))
        #expect(mapping.size == .max)
        #expect(mapping.permissions.description == "--xs")
        #expect(try #require(Mapping("ffffffffffffffff-ffffffffffffffff --xs 00000000 08:02 1")).size == 0)
    }

    @Test(arguments: [("0", 0), ("9", 9), ("a", 10), ("z", 35), ("A", 10), ("Z", 35), ("zZ", 35 * 36 + 35)])
    func `each digit up to the thirty-sixth has its value`(text: String, value: UInt64) {
        #expect(UInt64(digits: text.utf8, radix: 36) == value)
    }

    @Test(arguments: ["", "/", ":", "@", "[", "`", "{", "g", "G"])
    func `a byte that is no digit of the radix makes no number`(text: String) {
        #expect(UInt64(digits: text.utf8, radix: 16) == nil)
    }

    @Test func `the largest number of a width is read, and the next is none`() {
        #expect(UInt8(digits: "255".utf8) == 255)
        #expect(UInt8(digits: "256".utf8) == nil)
        #expect(UInt8(digits: "260".utf8) == nil)
        #expect(UInt64(digits: "18446744073709551615".utf8) == .max)
        #expect(UInt64(digits: "18446744073709551616".utf8) == nil)
    }

    @Test func `a part ends before its separator, and the rest starts after it`() {
        var text = Array("a::b".utf8)[...]
        #expect(text.part(before: UInt8(ascii: ":")).elementsEqual("a".utf8))
        #expect(text.part(before: UInt8(ascii: ":")).isEmpty)
        #expect(text.elementsEqual("b".utf8))
        #expect(text.part(before: UInt8(ascii: ":")).elementsEqual("b".utf8))
        #expect(text.isEmpty)
        #expect(text.part(before: UInt8(ascii: ":")).isEmpty)
    }
}

#if os(Linux)

    extension `Linux.Process.Map Tests`.Test.Unit {
        @Test func `a read that a signal ended is made again`() throws {
            var codes: [Error::Error.Code] = [.EINTR, .EINTR]
            var calls = 0
            let count = try Linux.Process.mapped { () throws(ISO.`9945`.Kernel.IO.Read.Error) in
                calls += 1
                if let code = codes.popLast() { throw ISO.`9945`.Kernel.IO.Read.Error(code: code) }
                return 7
            }
            #expect(count == 7)
            #expect(calls == 3)
        }

        @Test func `memory that is not there reads as nothing, and another failure throws`() throws {
            #expect(try Linux.Process.mapped { () throws(ISO.`9945`.Kernel.IO.Read.Error) in throw ISO.`9945`.Kernel.IO.Read.Error(code: .EIO) } == 0)
            #expect(try Linux.Process.mapped { () throws(ISO.`9945`.Kernel.IO.Read.Error) in throw ISO.`9945`.Kernel.IO.Read.Error(code: .EFAULT) } == 0)
            #expect(throws: Linux.Process.Error.platform(Error::Error(code: .EINVAL))) {
                try Linux.Process.mapped { () throws(ISO.`9945`.Kernel.IO.Read.Error) in throw ISO.`9945`.Kernel.IO.Read.Error(code: .EINVAL) }
            }
        }

        @Test func `a file that opens and cannot be read throws the kernel's code`() throws {
            #expect(throws: Linux.Process.Error.platform(Error::Error(code: .EISDIR))) {
                try Linux.Process.text(at: "/")
            }
        }

        @Test func `a failure to open says what it was`() {
            #expect(Linux.Process.Error(.path(.notFound)) == .missing)
            #expect(Linux.Process.Error(.handle(.invalid)) == .platform(Error::Error(code: .EBADF)))
            #expect(Linux.Process.Error(.platform(Error::Error(code: .EPERM))) == .forbidden)
            #expect(Linux.Process.Error(.platform(Error::Error(code: .EIO))) == .platform(Error::Error(code: .EIO)))
        }
    }

#endif
