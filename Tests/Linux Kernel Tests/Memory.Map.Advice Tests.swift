#if os(Linux)
    import ISO_9945_C_Library
    import Linux_Kernel
    import Memory
    import Testing

    extension Memory.Map.Advice {
        @Suite struct `Linux Tests` {}
    }

    @safe private struct Mapping: ~Copyable {
        let base: UnsafeMutableRawPointer
        let count: Int

        init(_ sharing: Int32) throws {
            let count = 4 << 20
            let mapped = unsafe mmap(nil, count, PROT_READ | PROT_WRITE, sharing | MAP_ANONYMOUS, -1, 0)
            let base = unsafe try #require(mapped)
            try #require(unsafe base != MAP_FAILED)
            unsafe self.base = unsafe base
            self.count = count
        }

        deinit { unsafe munmap(base, count) }

        func advise(_ advice: Memory.Map.Advice) throws {
            try #require(unsafe madvise(base, count, advice.rawValue) == 0)
        }

        func flags() throws -> [Substring] {
            let file = unsafe try #require(fopen("/proc/self/smaps", "r"))
            defer { unsafe fclose(file) }
            let address = unsafe UInt(bitPattern: base)
            var isFound = false
            var line = [CChar](repeating: 0, count: 4096)
            while unsafe fgets(&line, 4096, file) != nil {
                let text = String(decoding: line.prefix { $0 != 0 && $0 != 10 }.map(UInt8.init(bitPattern:)), as: UTF8.self)
                let bounds = text.prefix { $0 != " " }.split(separator: "-").compactMap { UInt($0, radix: 16) }
                if bounds.count == 2, bounds[0] <= address, address < bounds[1] { isFound = true }
                if isFound, text.hasPrefix("VmFlags:") { return text.split(separator: " ") }
            }
            Issue.record("the mapping is not in the map")
            return []
        }
    }

    extension Memory.Map.Advice.`Linux Tests` {
        static let hasHugePages = unsafe access("/sys/kernel/mm/transparent_hugepage/enabled", F_OK) == 0

        @Test func `memory is left out of a dump and taken back in`() throws {
            let mapping = try Mapping(MAP_PRIVATE)
            try mapping.advise(.dontDump)
            #expect(try mapping.flags().contains("dd"))
            try mapping.advise(.doDump)
            #expect(try !mapping.flags().contains("dd"))
        }

        @Test(.enabled(if: hasHugePages, "needs a kernel with transparent huge pages"))
        func `memory asks for huge pages and refuses them`() throws {
            let mapping = try Mapping(MAP_PRIVATE)
            try mapping.advise(.hugePage)
            #expect(try mapping.flags().contains("hg"))
            try mapping.advise(.noHugePage)
            #expect(try mapping.flags().contains("nh"))
        }

        @Test func `removed shared memory reads as zero`() throws {
            let mapping = try Mapping(MAP_SHARED)
            unsafe mapping.base.storeBytes(of: 7, as: UInt8.self)
            try mapping.advise(.remove)
            #expect(unsafe mapping.base.load(as: UInt8.self) == 0)
        }
    }
#endif
