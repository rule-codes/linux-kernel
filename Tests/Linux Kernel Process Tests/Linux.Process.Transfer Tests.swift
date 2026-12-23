import Linux_Kernel_Process
import Testing

@Suite
struct `Linux.Process.Transfer Tests` {
    static let text = """
        rchar: 323934931
        wchar: 323929600
        syscr: 632687
        syscw: 632675
        read_bytes: 4096
        write_bytes: 323932160
        cancelled_write_bytes: 0

        """

    @Test func `the bytes of calls and of storage are read from their lines`() throws {
        let transfer = try Linux.Process.Transfer(parsing: Self.text)
        #expect(transfer.calls.read == Cardinal(UInt(323_934_931)))
        #expect(transfer.calls.written == Cardinal(UInt(323_929_600)))
        #expect(transfer.storage.read == Cardinal(UInt(4096)))
        #expect(transfer.storage.written == Cardinal(UInt(323_932_160)))
    }

    @Test func `a text without one of the lines is malformed after its end`() {
        #expect(throws: Linux.Process.Error.malformed(line: 4)) {
            try Linux.Process.Transfer(parsing: "rchar: 1\nwchar: 1\nread_bytes: 1\n")
        }
    }

    @Test(arguments: ["rchar: -1\n", "rchar:\n", "rchar: 1 kB\n", "rchar: 18446744073709551616\n"])
    func `a value that is no count is malformed`(_ text: Swift.String) {
        #expect(throws: Linux.Process.Error.malformed(line: 1)) {
            try Linux.Process.Transfer(parsing: text)
        }
    }

    #if os(Linux)
        @Test func `reading a file raises the bytes read by calls`() throws {
            let before = try Linux.Process.Transfer(of: .current)
            _ = try Linux.Process.Status(of: .current)
            let after = try Linux.Process.Transfer(of: .current)
            #expect(after.calls.read > before.calls.read)
            #expect(after.calls.written >= before.calls.written)
            #expect(after.storage.read >= before.storage.read)
            #expect(after.storage.written >= before.storage.written)
        }
    #endif
}

#if os(Linux)
    import ISO_9945_Kernel_Process
#endif
