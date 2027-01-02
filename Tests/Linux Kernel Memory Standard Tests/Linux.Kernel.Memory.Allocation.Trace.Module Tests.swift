#if os(Linux)

    import Cardinal
    import DWARF
    import Glibc
    import Linux_Kernel
    @testable import Linux_Kernel_Memory_Standard
    import Path
    import Testing
    import TIS_ELF

    @Suite
    struct `Linux.Kernel.Memory.Allocation.Trace.Module Tests` {
        typealias Trace = Linux.Kernel.Memory.Allocation.Trace

        struct Stop: Swift.Error {}

        private static func module(_ change: (inout [UInt8]) throws -> Void) throws -> Trace.Module {
            let program = unsafe try #require(fopen("/proc/self/exe", "rb"))
            unsafe fseek(program, 0, SEEK_END)
            var bytes = [UInt8](repeating: 0, count: unsafe ftell(program))
            unsafe rewind(program)
            let read = unsafe fread(&bytes, 1, bytes.count, program)
            unsafe fclose(program)
            try #require(read == bytes.count)
            try change(&bytes)

            var template = Array("/tmp/linux-kernel-module-XXXXXX".utf8CString)
            let descriptor = unsafe mkstemp(&template)
            try #require(descriptor >= 0)
            let name = String(decoding: template.dropLast().map(UInt8.init(bitPattern:)), as: UTF8.self)
            defer { unsafe unlink(name) }
            let file = unsafe try #require(fdopen(descriptor, "wb"))
            let written = unsafe fwrite(bytes, 1, bytes.count, file)
            unsafe fclose(file)
            try #require(written == bytes.count)
            return Trace.Module(reading: try Path(validating: name))
        }

        @Test func `a program at fixed addresses is read without the address it is loaded at`() throws {
            let moved = try Self.module { _ in }
            let fixed = try Self.module { $0[16] = 2 }
            let symbol = try #require(moved.functions.first { symbol in moved.functions.count { $0.value == symbol.value } == 1 })
            let line = try #require(moved.lines.first { $0.number > 0 })

            let address = UInt(symbol.value)
            #expect(fixed.function(at: address, loadedAt: 4096)?.start == address)
            #expect(moved.function(at: address + 4096, loadedAt: 4096)?.start == address + 4096)
            #expect(moved.function(at: address + 4096, loadedAt: 4096)?.name == symbol.name)
            #expect(fixed.line(at: UInt(line.start), loadedAt: 4096) != nil)
            #expect(moved.line(at: UInt(line.start) + 4096, loadedAt: 4096) != nil)

            #expect(moved.lines.allSatisfy { $0.start < $0.end })
            let isolated = zip(moved.lines, moved.lines.dropFirst()).first { line, next in
                line.number > 0 && line.end < next.start
            }
            let end = try #require(isolated).0.end
            #expect(moved.line(at: UInt(end) - 1, loadedAt: 0) != nil)
            #expect(moved.line(at: UInt(end), loadedAt: 0) == nil)

            #expect(moved.function(at: 0, loadedAt: 0) == nil)
            #expect(moved.line(at: 0, loadedAt: 0) == nil)
            let last = try #require(moved.functions.last)
            #expect(moved.function(at: UInt(last.value + last.size), loadedAt: 0) == nil)
            #expect(moved.function(at: UInt(last.value + last.size) - 1, loadedAt: 0)?.start == UInt(last.value))
        }

        @Test func `a program whose lines cannot be read still has its functions`() throws {
            let module = try Self.module { bytes in
                let file = try TIS.ELF.File(bytes)
                let section = try #require(file.section(".debug_line"))
                let contents = file.contents(of: section)
                for index in contents.indices.prefix(64) { bytes[index] = 0xEE }
            }
            #expect(module.lines.isEmpty)
            #expect(!module.functions.isEmpty)
        }

        @Test(arguments: ["/nowhere/library.so", "/dev/null", "/proc/self/maps"] as [Path])
        func `a file that is not there, or is no program, names nothing`(path: Path) {
            let module = Trace.Module(reading: path)
            #expect(module.functions.isEmpty)
            #expect(module.lines.isEmpty)
            #expect(module.function(at: 4096, loadedAt: 0) == nil)
        }

        @Test func `a row covers the addresses up to the next, and a row of none, or of no file, is left out`() {
            func row(_ address: UInt64, file: UInt64 = 0, line: UInt64, end: Bool = false) -> DWARF.Line.Row {
                DWARF.Line.Row(address: address, file: file, line: line, column: 0, isSequenceEnd: end)
            }
            let program = DWARF.Line.Program(
                version: 5,
                directories: ["/source", ""],
                files: [
                    .init(name: "a.swift", directory: 0), .init(name: "/b.swift", directory: 0),
                    .init(name: "c.swift", directory: 1), .init(name: "d.swift", directory: 9), .init(name: "", directory: 1),
                ],
                rows: [
                    row(80, line: 8), row(90, line: 0, end: true),
                    row(10, line: 1), row(10, line: 2), row(20, file: 1, line: 3), row(30, file: 2, line: 4),
                    row(40, file: 3, line: 5), row(50, file: 4, line: 6), row(60, file: 9, line: 7), row(70, line: 0, end: true),
                ]
            )
            let lines = Trace.Module.Line.all(in: [program])
            #expect(lines.map(\.start) == [10, 20, 30, 40, 80])
            #expect(lines.map(\.end) == [20, 30, 40, 50, 90])
            #expect(lines.map(\.number) == [2, 3, 4, 5, 8])
            #expect(lines.map(\.file.string) == ["/source/a.swift", "/b.swift", "c.swift", "d.swift", "/source/a.swift"])
        }

        @Test func `an address in no module has no frame`() {
            #expect(Trace.frames([0, 8]).isEmpty)
        }

        @Test func `the last element that starts at or before a value is found at any length`() {
            for count in 0..<9 {
                let starts = (0..<UInt64(count)).map { $0 * 10 + 5 }
                for value in 0..<UInt64(100) {
                    #expect(starts.last(startingBy: value) { $0 } == starts.last { $0 <= value })
                }
            }
        }

        @Test func `more calls than memory can hold are not recorded, and the body does not run`() {
            var ran = false
            #expect(Trace.record(depth: Cardinal(32), capacity: .max) { ran = true } == nil)
            #expect(!ran)
        }

        @Test func `the calls past the capacity are counted as lost`() throws {
            let trace = try #require(
                Trace.record(depth: Cardinal(4), capacity: .one) { for _ in 0..<3 { unsafe free(keep(malloc(24))) } }
            )
            #expect(trace.calls.count == 1)
            #expect(trace.lost >= Cardinal(2))
        }

        @Test func `a body that throws ends its recording`() throws {
            for _ in 0..<40 {
                #expect(throws: Stop.self) {
                    try Trace.record(depth: .one, capacity: Cardinal(16)) { () throws(Stop) in throw Stop() }
                }
            }
            #expect(Trace.record(depth: .one, capacity: Cardinal(16)) {} != nil)
        }
    }

#endif
