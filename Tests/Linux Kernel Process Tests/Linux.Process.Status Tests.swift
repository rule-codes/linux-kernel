import Linux_Kernel_Process
import Testing

enum `Linux.Process.Status Tests` {}

extension `Linux.Process.Status Tests` {
    @Suite
    struct Test {}

    static let status = """
        Name:\trule-codes-host
        Umask:\t0022
        State:\tS (sleeping)
        Pid:\t1
        VmPeak:\t  912340 kB
        VmSize:\t  900000 kB
        VmHWM:\t  301212 kB
        VmRSS:\t  250000 kB
        Threads:\t14
        voluntary_ctxt_switches:\t150

        """
}

extension `Linux.Process.Status Tests`.Test {
    @Test func `the resident, peak and virtual bytes and the threads are read from their lines`() throws {
        let status = try Linux.Process.Status(parsing: `Linux.Process.Status Tests`.status)
        #expect(status.resident == Cardinal(UInt(250_000 * 1024)))
        #expect(status.peak == Cardinal(UInt(301_212 * 1024)))
        #expect(status.virtual == Cardinal(UInt(900_000 * 1024)))
        #expect(status.threads == Cardinal(UInt(14)))
    }

    @Test func `a status without its virtual line is malformed`() {
        #expect(throws: Linux.Process.Error.malformed(line: 4)) {
            try Linux.Process.Status(parsing: "VmRSS:\t1 kB\nVmHWM:\t1 kB\nThreads:\t1\n")
        }
    }

    @Test func `a status without its resident line is malformed`() {
        #expect(throws: Linux.Process.Error.self) {
            try Linux.Process.Status(parsing: "VmSize:\t1 kB\nVmHWM:\t1 kB\nThreads:\t1\n")
        }
    }

    @Test func `a size in a unit other than kB is malformed`() {
        #expect(throws: Linux.Process.Error.malformed(line: 1)) {
            try Linux.Process.Status(parsing: "VmRSS:\t1 MB\nVmHWM:\t1 kB\nThreads:\t1\n")
        }
    }
}

#if os(Linux)
    import ISO_9945_Kernel_Process

    extension `Linux.Process.Status Tests`.Test {
        @Test func `the current process has memory and a thread`() throws {
            let status = try Linux.Process.Status(of: .current)
            #expect(status.resident > Cardinal(UInt(0)))
            #expect(status.peak >= status.resident)
            #expect(status.virtual >= status.resident)
            #expect(status.threads >= Cardinal(UInt(1)))
        }
    }
#endif

extension `Linux.Process.Status Tests`.Test {
    @Test(arguments: ["VmRSS:\t\n", "VmRSS:\tx kB\n", "VmRSS:\t1 kB 2\n", "VmRSS:\t18014398509481984 kB\n"])
    func `a line without its number, or with a size past the largest, is malformed`(line: Swift.String) {
        #expect(throws: Linux.Process.Error.malformed(line: 1)) { try Linux.Process.Status(parsing: line) }
    }
}
