import ISO_9945_C_Library
import ISO_9945_Kernel_Process
import Path
import Testing

@testable import Linux_Kernel_Thread

enum `Linux.Thread.Stack Tests` {}

extension `Linux.Thread.Stack Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite(.serialized) struct Integration {}
    }

    typealias Mapping = Linux.Process.Mapping

    static let page: UInt = 4096

    static var pageSize: Memory.Page.Size { Memory.Page.Size(Cardinal(page)) }

    static func guardian(at address: UInt) -> Mapping {
        Mapping(
            range: address..<(address + page),
            permissions: .init(read: false, write: false, execute: false)
        )
    }

    static func memory(at address: UInt, size: UInt, backing: Mapping.Backing? = nil) -> Mapping {
        Mapping(
            range: address..<(address + size),
            permissions: .init(read: true, write: true, execute: false),
            backing: backing
        )
    }

    static func stack(at address: UInt, size: UInt, backing: Mapping.Backing? = nil) -> [Mapping] {
        [guardian(at: address), memory(at: address + page, size: size, backing: backing)]
    }

    static func layout(_ mappings: [Mapping], guards: [Range<UInt>] = []) -> Linux.Thread.Stack.Layout {
        Linux.Thread.Stack.Layout(Linux.Process.Map(mappings), guards: guards, page: pageSize)
    }
}

extension `Linux.Thread.Stack Tests`.Test.Unit {
    typealias Tests = `Linux.Thread.Stack Tests`

    @Test func `guarded anonymous mappings of one size are the stacks`() {
        let size: UInt = 512 * 1024
        let layout = Tests.layout(
            [Tests.memory(at: 0x1000_0000, size: 0x21000, backing: .region(.heap))]
                + Tests.stack(at: 0x7000_0000, size: size)
                + Tests.stack(at: 0x7100_0000, size: size)
                + Tests.stack(at: 0x7200_0000, size: size)
                + [Tests.memory(at: 0x7ffe_0000_0000, size: 0x21000, backing: .region(.stack))]
        )
        #expect(layout.size == Cardinal(size))
        #expect(layout.mappings.map(\.range.lowerBound) == [0x7000_1000, 0x7100_1000, 0x7200_1000])
    }

    @Test func `the most common size wins over other guarded mappings`() {
        let layout = Tests.layout(
            Tests.stack(at: 0x6000_0000, size: 8 * 1024 * 1024)
                + Tests.stack(at: 0x7000_0000, size: 512 * 1024)
                + Tests.stack(at: 0x7100_0000, size: 512 * 1024)
                + Tests.stack(at: 0x7200_0000, size: 64 * 1024)
        )
        #expect(layout.size == 524_288)
        #expect(layout.mappings.count == 2)
    }

    @Test func `sizes up to four pages apart count together`() {
        let size: UInt = 512 * 1024
        let page = Tests.page
        let layout = Tests.layout(
            Tests.stack(at: 0x7000_0000, size: size)
                + Tests.stack(at: 0x7100_0000, size: size)
                + Tests.stack(at: 0x7200_0000, size: size - 4 * page)
                + Tests.stack(at: 0x7300_0000, size: size + 4 * page)
                + Tests.stack(at: 0x7400_0000, size: size + 5 * page)
                + Tests.stack(at: 0x7500_0000, size: size - 5 * page)
        )
        #expect(layout.size == Cardinal(size))
        #expect(layout.mappings.count == 4)
    }

    @Test func `guard pages split one mapping into its stacks`() {
        let slot: UInt = 256 * 1024
        let base: UInt = 0x7000_0000
        let merged = Tests.memory(at: base, size: 3 * slot)
        let guards = [base, base + slot, base + 2 * slot].map { $0..<($0 + Tests.page) }

        let layout = Tests.layout([merged], guards: guards)
        #expect(layout.size == Cardinal(slot - Tests.page))
        #expect(layout.mappings.map(\.range) == guards.map { $0.upperBound..<($0.lowerBound + slot) })
    }

    @Test func `both kinds of guard count together`() {
        let slot: UInt = 256 * 1024
        let layout = Tests.layout(
            Tests.stack(at: 0x6000_0000, size: slot - Tests.page)
                + [Tests.memory(at: 0x7000_0000, size: 2 * slot)],
            guards: [0x7000_0000..<0x7000_1000, 0x7004_0000..<0x7004_1000]
        )
        #expect(layout.mappings.count == 3)
        #expect(layout.size == Cardinal(slot - Tests.page))
    }
}

extension `Linux.Thread.Stack Tests`.Test.`Edge Case` {
    typealias Tests = `Linux.Thread.Stack Tests`

    @Test func `no mappings give no stacks`() {
        let layout = Tests.layout([])
        #expect(layout.size == .zero)
        #expect(layout.mappings.isEmpty)
    }

    @Test func `a mapping that does not touch its guard is not a candidate`() {
        let layout = Tests.layout([Tests.guardian(at: 0x7000_0000), Tests.memory(at: 0x7000_2000, size: 0x80000)])
        #expect(layout.mappings.isEmpty)
    }

    @Test func `a mapping with a file or a pseudo-path is not a candidate`() {
        let layout = Tests.layout(
            Tests.stack(at: 0x7000_0000, size: 0x80000, backing: .file("/usr/lib/libc.so.6"))
                + Tests.stack(at: 0x7100_0000, size: 0x80000, backing: .region(.stack))
        )
        #expect(layout.mappings.isEmpty)
    }

    @Test func `a named anonymous mapping is a candidate`() {
        let layout = Tests.layout(Tests.stack(at: 0x7000_0000, size: 0x80000, backing: .region(.anonymous(name: "glibc: pthread stack: 7"))))
        #expect(layout.mappings.count == 1)
    }

    @Test func `a mapping that cannot be written is not a candidate`() {
        var readOnly = Tests.memory(at: 0x7000_1000, size: 0x80000)
        readOnly.permissions.write = false
        #expect(Tests.layout([Tests.guardian(at: 0x7000_0000), readOnly]).mappings.isEmpty)
    }

    @Test func `the mapping after a readable one is not a candidate`() {
        let layout = Tests.layout([
            Tests.memory(at: 0x7000_0000, size: Tests.page),
            Tests.memory(at: 0x7000_1000, size: 0x80000),
        ])
        #expect(layout.mappings.isEmpty)
    }

    @Test func `a guard at the top of a mapping starts no stack`() {
        let layout = Tests.layout([Tests.memory(at: 0x7000_0000, size: 0x80000)], guards: [0x7007_f000..<0x7008_0000])
        #expect(layout.mappings.isEmpty)
    }

    @Test func `equal counts choose the larger size`() {
        let layout = Tests.layout(Tests.stack(at: 0x7000_0000, size: 0x80000) + Tests.stack(at: 0x7100_0000, size: 0x800000))
        #expect(layout.size == 0x800000)
        #expect(layout.mappings.count == 1)
    }
}

#if os(Linux)

    extension `Linux.Thread.Stack Tests` {

        struct Fixture: ~Copyable {
            let process: pid_t
            let input: Int32
            let output: Int32

            static var path: String {
                var buffer = [CChar](repeating: 0, count: 4096)
                let count = unsafe readlink("/proc/self/exe", &buffer, buffer.count)
                let executable = String(decoding: buffer.prefix(max(count, 0)).map { UInt8(bitPattern: $0) }, as: UTF8.self)
                let directory = executable[..<(executable.lastIndex(of: "/") ?? executable.startIndex)]
                return "\(directory)/linux-thread-stack-fixture"
            }

            init?(_ arguments: [String]) {
                var toChild: [Int32] = [0, 0]
                var fromChild: [Int32] = [0, 0]
                guard unsafe pipe(&toChild) == 0, unsafe pipe(&fromChild) == 0 else { return nil }
                for descriptor in toChild + fromChild {
                    guard fcntl(descriptor, F_SETFD, FD_CLOEXEC) == 0 else { return nil }
                }

                var actions = unsafe posix_spawn_file_actions_t()
                unsafe posix_spawn_file_actions_init(&actions)
                defer { unsafe posix_spawn_file_actions_destroy(&actions) }
                unsafe posix_spawn_file_actions_adddup2(&actions, toChild[0], 0)
                unsafe posix_spawn_file_actions_adddup2(&actions, fromChild[1], 1)

                let path = Self.path
                var argv: [UnsafeMutablePointer<CChar>?] = unsafe ([path] + arguments).map { unsafe strdup($0) } + [nil]
                defer { for unsafe pointer in unsafe argv { unsafe free(pointer) } }

                var process: pid_t = 0
                let result = unsafe posix_spawn(&process, path, &actions, nil, &argv, environ)
                close(toChild[0])
                close(fromChild[1])
                guard result == 0 else {
                    close(toChild[1])
                    close(fromChild[0])
                    return nil
                }

                self.process = process
                self.input = toChild[1]
                self.output = fromChild[0]
            }

            func line() -> String {
                var bytes: [UInt8] = []
                var byte: UInt8 = 0
                while true {
                    let count = unsafe read(output, &byte, 1)
                    if count < 0 && errno == EINTR { continue }
                    if count <= 0 || byte == UInt8(ascii: "\n") { break }
                    bytes.append(byte)
                }
                return String(decoding: bytes, as: UTF8.self)
            }

            consuming func finish() -> Int32 {
                close(input)
                close(output)
                var status: Int32 = 0
                while unsafe waitpid(process, &status, 0) < 0 && errno == EINTR {}
                return (status & 0x7f) == 0 ? (status >> 8) & 0xff : -1
            }
        }

        static func measure(_ arguments: [String]) -> (ready: String, use: Result<Linux.Thread.Stack.Use, Linux.Process.Error>)? {
            guard let fixture = Fixture(arguments) else { return nil }
            let ready = fixture.line()
            let use = Result { () throws(Linux.Process.Error) in try Linux.Thread.Stack.Use(of: .init(fixture.process)) }
            #expect(fixture.finish() == 0)
            return (ready, use)
        }

        static func bytes(_ value: Cardinal) -> Int { Int(value.rawValue) }
    }

    extension `Linux.Thread.Stack Tests`.Test.Integration {
        typealias Tests = `Linux.Thread.Stack Tests`

        static let depth = 512
        static let frame = 1024

        @Test func `a process with known threads reads back their count, size and peak`() throws {
            let size = 2 * 1024 * 1024
            let (ready, result) = try #require(Tests.measure(["stacks", "5", "\(size)", "\(Self.depth)"]))
            #expect(ready == "ready")
            let use = try result.get()

            let page = Int(sysconf(Int32(_SC_PAGESIZE)))
            #expect(use.count == 5)
            #expect(abs(Tests.bytes(use.size) - size) <= 4 * page)
            #expect(Tests.bytes(use.peak) >= Self.depth * Self.frame)
            #expect(Tests.bytes(use.peak) <= 2 * Self.depth * Self.frame)
            #expect(use.peak < use.size)
        }

        @Test func `stacks with guard pages inside one mapping read back their count, size and peak`() throws {
            let size = 1024 * 1024
            let (ready, result) = try #require(Tests.measure(["guarded", "4", "\(size)", "\(Self.depth)"]))
            guard ready != "unsupported" else { return }
            #expect(ready == "ready")
            let use = try result.get()

            let page = Int(sysconf(Int32(_SC_PAGESIZE)))
            #expect(use.count == 4)
            #expect(Tests.bytes(use.size) == size - page)
            #expect(Tests.bytes(use.peak) >= Self.depth * Self.frame)
            #expect(Tests.bytes(use.peak) <= 2 * Self.depth * Self.frame)
        }

        @Test func `pagemap finds a guard page inside a mapping`() throws {
            let page = UInt(sysconf(Int32(_SC_PAGESIZE)))
            let size = 8 * page
            let flags = MAP_PRIVATE | MAP_ANONYMOUS
            let base = unsafe try #require(mmap(nil, Int(size), PROT_READ | PROT_WRITE, flags, -1, 0))
            unsafe try #require(base != MAP_FAILED)
            defer { unsafe munmap(base, Int(size)) }
            guard unsafe madvise(base + 2 * Int(page), 2 * Int(page), 102) == 0 else { return }

            let start = UInt(bitPattern: base)
            let pagemap = try Linux.Process.Pagemap(of: .current)
            var guards: [Range<UInt>] = []
            try pagemap.guards(in: start..<(start + size), page: page, into: &guards)
            guard !guards.isEmpty else { return }
            #expect(guards == [(start + 2 * page)..<(start + 4 * page)])
        }

        @Test func `threads that do not recurse use little of their stacks`() throws {
            let (ready, result) = try #require(Tests.measure(["stacks", "3", "1048576", "0"]))
            #expect(ready == "ready")
            let use = try result.get()
            #expect(use.count == 3)
            #expect(use.peak > .zero)
            #expect(use.peak < 65_536)
        }

        @Test func `a process that has ended is missing`() throws {
            guard let fixture = Tests.Fixture(["none"]) else {
                Issue.record("cannot start the fixture")
                return
            }
            let process = fixture.process
            #expect(fixture.finish() == 64)
            #expect(throws: Linux.Process.Error.missing) {
                try Linux.Thread.Stack.Use(of: .init(process))
            }
        }

        @Test func `a process the caller may not read is forbidden`() throws {
            var target = getpid()
            if getuid() != 0 {
                var status = stat()
                guard unsafe stat("/proc/1", &status) == 0, status.st_uid != getuid() else { return }
                target = 1
            }
            guard let fixture = Tests.Fixture(["forbidden", "\(target)"]) else {
                Issue.record("cannot start the fixture")
                return
            }
            #expect(fixture.finish() == 0)
        }
    }

#endif

extension `Linux.Thread.Stack Tests`.Test.`Edge Case` {
    @Test func `guards side by side bound no stack between them`() {
        let layout = Tests.layout(
            [Tests.memory(at: 0x7000_0000, size: 0x80000)],
            guards: [0x7000_0000..<0x7000_1000, 0x7000_1000..<0x7000_2000, 0x7000_2000..<0x7000_3000]
        )
        #expect(layout.mappings.map(\.range) == [0x7000_3000..<0x7008_0000])
    }

    @Test func `pages past a quarter of the address space bring every size near`() {
        let mappings = Tests.stack(at: 0x7000_0000, size: 0x1000) + Tests.stack(at: 0x7100_0000, size: 0x80_0000)
        let layout = Linux.Thread.Stack.Layout(Linux.Process.Map(mappings), page: Memory.Page.Size(Cardinal(UInt.max)))
        #expect(layout.size == 0x80_0000)
        #expect(layout.mappings.count == 2)
    }
}

#if os(Linux)

    extension `Linux.Thread.Stack Tests` {
        static func used(_ size: UInt, at base: UInt = 0x7000_0000, set: [UInt], readable: UInt = 0) throws -> UInt {
            var block = [UInt8](repeating: 0xFF, count: 8192)
            var span = block.mutableSpan
            return try span.withUnsafeMutableBytes { buffer in
                try unsafe Linux.Thread.Stack.used(of: base..<(base + size), buffer: buffer) { address, part in
                    let start = address - base
                    guard start >= readable else { return 0 }
                    for index in part.indices { unsafe part[index] = set.contains(start + UInt(index)) ? 1 : 0 }
                    return Cardinal(UInt(part.count))
                }
            }
        }
    }

    extension `Linux.Thread.Stack Tests`.Test.Unit {
        @Test(arguments: [0, 7, 8, 4095, 4096, 8191, 8192, 12287, 16383] as [UInt])
        func `a stack is used from its lowest byte that is not zero`(offset: UInt) throws {
            #expect(try Tests.used(16384, set: [offset, 16383]) == 16384 - offset)
        }

        @Test func `a stack of zeros is not used`() throws {
            #expect(try Tests.used(20480, set: []) == 0)
        }
    }

    extension `Linux.Thread.Stack Tests`.Test.`Edge Case` {
        @Test func `pages that cannot be read are passed over`() throws {
            #expect(try Tests.used(16384, set: [100, 9000], readable: 8192) == 16384 - 9000)
            #expect(try Tests.used(16384, set: [100], readable: 16384) == 0)
        }

        @Test func `a stack at the top of the address space that cannot be read is not used`() throws {
            #expect(try Tests.used(4095, at: .max - 4095, set: [], readable: .max) == 0)
        }

        @Test(arguments: 0..<20) func `the first byte that is not zero is found at any place and any length`(index: Int) {
            var bytes = [UInt8](repeating: 0, count: 20)
            #expect(bytes.withUnsafeBytes { unsafe Linux.Thread.Stack.firstNonZero($0) } == nil)
            bytes[index] = 1
            bytes[19] = 1
            #expect(bytes.withUnsafeBytes { unsafe Linux.Thread.Stack.firstNonZero($0) } == index)
        }

        @Test func `a range without a whole page, or past what a process has, holds no guards`() throws {
            let pagemap = try Linux.Process.Pagemap(of: .current)
            var guards: [Range<UInt>] = []
            try pagemap.guards(in: 0x1000..<0x1fff, page: 4096, into: &guards)
            try pagemap.guards(in: (1 << 62)..<(1 << 62 + 0x4000), page: 4096, into: &guards)
            #expect(guards.isEmpty)
        }

        @Test func `guards at the end of a range are found, and pages smaller than any of Linux have none`() throws {
            let page = UInt(sysconf(Int32(_SC_PAGESIZE)))
            let base = unsafe try #require(mmap(nil, Int(4 * page), PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0))
            unsafe try #require(base != MAP_FAILED)
            defer { unsafe munmap(base, Int(4 * page)) }
            guard unsafe madvise(base + 2 * Int(page), 2 * Int(page), 102) == 0 else { return }

            let start = UInt(bitPattern: base)
            let range = start..<(start + 4 * page)
            let pagemap = try Linux.Process.Pagemap(of: .current)
            var guards: [Range<UInt>] = []
            for size in [0, 4095] as [UInt] { try pagemap.guards(in: range, page: size, into: &guards) }
            #expect(guards.isEmpty)
            try pagemap.guards(in: range, page: page, into: &guards)
            guard !guards.isEmpty else { return }
            #expect(guards == [(range.lowerBound + 2 * page)..<range.upperBound])
        }
    }

#endif
