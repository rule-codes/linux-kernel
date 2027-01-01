#if os(Linux)

    import Glibc
    import ISO_9945_Kernel_Process
    @testable import Linux_Kernel_Process
    import Path
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite
    struct `Linux.Process.Descriptors Tests` {

        @Test(.hang) func `four hundred more descriptors are counted, past one read of the directory`() async {
            await #expect(processExitsWith: .success) {
                let before = Int(bitPattern: try Linux.Process.Descriptors(of: .current).count)
                let copies = (0..<400).map { _ in dup(1) }
                defer { for copy in copies { close(copy) } }
                let after = Int(bitPattern: try Linux.Process.Descriptors(of: .current).count)
                #expect(copies.allSatisfy { $0 >= 0 })
                #expect(after - before == 400)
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
    }
#endif
