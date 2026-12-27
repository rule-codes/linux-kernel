#if os(Linux)

    import ISO_9945_Kernel_File
    @testable import Linux_Kernel_Process
    import Testing

    @Suite
    struct `Linux.Process.Pagemap Tests` {
        private static func guards(
            pages: UInt,
            first: UInt = 0x70000,
            marked: Set<UInt>,
            most: Int = 4096,
            end: UInt = .max
        ) throws(Linux.Process.Error) -> [Range<UInt>] {
            var runs: [Range<UInt>] = []
            try unsafe Linux.Process.Pagemap.guards(in: (first * 4096)..<((first + pages) * 4096), page: 4096, into: &runs) {
                offset,
                buffer in
                let entries = unsafe buffer.bindMemory(to: UInt64.self)
                let start = UInt(offset.underlying) / 8 - first
                var count: UInt = 0
                while count < min(entries.count, most), start + count < end {
                    unsafe entries[Int(count)] = marked.contains(start + count) ? 1 << 58 : 1 << 63
                    count += 1
                }
                return Cardinal(count * 8)
            }
            return runs.map { ($0.lowerBound / 4096 - first)..<($0.upperBound / 4096 - first) }
        }

        @Test func `each run of guards is one range, at the start, inside and at the end`() throws {
            #expect(try Self.guards(pages: 10, marked: [0, 3, 4, 8, 9]) == [0..<1, 3..<5, 8..<10])
        }

        @Test func `a run goes on over the end of a read`() throws {
            #expect(try Self.guards(pages: 9000, marked: [4095, 4096, 8999]) == [4095..<4097, 8999..<9000])
            #expect(try Self.guards(pages: 10, marked: [2, 3], most: 3) == [2..<4])
        }

        @Test func `a run ends where the kernel has no more pages`() throws {
            #expect(try Self.guards(pages: 10, marked: [4, 5, 6], end: 6) == [4..<6])
            #expect(try Self.guards(pages: 10, marked: [1], end: 0).isEmpty)
        }
    }

#endif
