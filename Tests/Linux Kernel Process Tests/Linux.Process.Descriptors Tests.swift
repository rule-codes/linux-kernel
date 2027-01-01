#if os(Linux)

    import Glibc
    import ISO_9945_Kernel_Process
    @testable import Linux_Kernel_Process
    import Path
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite
    struct `Linux.Process.Descriptors Tests` {

        @Test(.hang) func `the descriptors a process holds are counted`() async {
            await #expect(processExitsWith: .success) {
                let copies = (0..<400).map { _ in dup(1) }
                defer { for copy in copies { close(copy) } }
                #expect(copies.allSatisfy { $0 >= 0 })
                let count = Int(bitPattern: try Linux.Process.Descriptors(of: .current).count)
                #expect(count >= 400)
            }
        }

        @Test func `a process that is not there is missing`() {
            #expect(throws: Linux.Process.Error.missing) {
                try Linux.Process.Descriptors(of: .init(Int32.max))
            }
        }
    }

#endif

#if os(Linux)
    extension `Linux.Process.Descriptors Tests` {
        @Test func `a file that is no directory has no descriptors to count`() throws {
            let path: Path = "/proc/self/stat"
            let file = try Linux.Process.open(path.view)
            #expect(throws: Linux.Process.Error.missing) { try Linux.Process.Descriptors(in: file) }
        }

        @Test func `a directory without entries counts none`() throws {
            var template = Array("/tmp/linux-kernel-empty-XXXXXX".utf8CString)
            let made = template.withUnsafeMutableBufferPointer { unsafe mkdtemp($0.baseAddress!) != nil }
            try #require(made)
            let name = String(decoding: template.dropLast().map(UInt8.init(bitPattern:)), as: UTF8.self)
            defer { unsafe rmdir(name) }
            let path = try Path(validating: name)
            #expect(try Linux.Process.Descriptors(in: Linux.Process.open(path.view)).count == 0)
        }

        @Test func `four hundred entries are counted, past one read of the directory`() throws {
            var template = Array("/tmp/linux-kernel-full-XXXXXX".utf8CString)
            let made = template.withUnsafeMutableBufferPointer { unsafe mkdtemp($0.baseAddress!) != nil }
            try #require(made)
            let name = String(decoding: template.dropLast().map(UInt8.init(bitPattern:)), as: UTF8.self)
            let files = (0..<400).map { "\(name)/\($0)" }
            defer {
                for file in files { unsafe unlink(file) }
                unsafe rmdir(name)
            }
            for file in files {
                let descriptor = unsafe creat(file, 0o600)
                try #require(descriptor >= 0)
                close(descriptor)
            }
            let path = try Path(validating: name)
            #expect(try Linux.Process.Descriptors(in: Linux.Process.open(path.view)).count == 400)
        }
    }
#endif
