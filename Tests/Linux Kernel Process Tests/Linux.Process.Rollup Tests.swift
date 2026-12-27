import Linux_Kernel_Process
import Testing

enum `Linux.Process.Rollup Tests` {}

extension `Linux.Process.Rollup Tests` {
    @Suite
    struct Test {}

    static let rollup = """
        55d09d14d000-7ffc90d17000 ---p 00000000 00:00 0                          [rollup]
        Rss:              300000 kB
        Pss:              290000 kB
        Anonymous:        250000 kB
        LazyFree:              0 kB
        AnonHugePages:    163840 kB

        """
}

extension `Linux.Process.Rollup Tests`.Test {
    @Test func `the resident, anonymous and huge bytes are read from their lines`() throws {
        let rollup = try Linux.Process.Rollup(parsing: `Linux.Process.Rollup Tests`.rollup)
        #expect(rollup.resident == Cardinal(UInt(300_000 * 1024)))
        #expect(rollup.anonymous == Cardinal(UInt(250_000 * 1024)))
        #expect(rollup.huge == Cardinal(UInt(163_840 * 1024)))
    }

    @Test func `a rollup without its huge pages line is malformed`() {
        #expect(throws: Linux.Process.Error.self) {
            try Linux.Process.Rollup(parsing: "Rss:\t1 kB\nAnonymous:\t1 kB\n")
        }
    }

    @Test func `a size in a unit other than kB is malformed`() {
        #expect(throws: Linux.Process.Error.malformed(line: 1)) {
            try Linux.Process.Rollup(parsing: "Rss:\t1 MB\nAnonymous:\t1 kB\nAnonHugePages:\t0 kB\n")
        }
    }
}

#if os(Linux)
    import ISO_9945_Kernel_Process

    extension `Linux.Process.Rollup Tests`.Test {
        @Test func `the current process has anonymous memory`() throws {
            let rollup = try Linux.Process.Rollup(of: .current)
            #expect(rollup.anonymous > Cardinal(UInt(0)))
            #expect(rollup.resident >= rollup.anonymous)
        }
    }
#endif
