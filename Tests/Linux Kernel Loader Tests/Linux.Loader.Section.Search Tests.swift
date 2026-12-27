#if Loader && os(Linux)
    import Linux
    @testable import Linux_Kernel_Loader
    import Loader
    import Testing

    @Suite struct `Linux.Loader.Section.Search Tests` {
        private static func collect(version: UInt, slot: Linux.Loader.Section.Slot, length: UInt) -> [Loader.Section.Bounds] {
            var search = Linux.Loader.Section.Search(slot: slot, bounds: [])
            let record: [UInt] = [version, 0x1000, 0, 0, 0x2000, 1, 0x3000, length, 0x4000, 3]
            record.withUnsafeBytes { unsafe search.collect(from: $0.baseAddress!) }
            return search.bounds
        }

        @Test func `a section is read from the two words of its slot`() throws {
            let slot = Linux.Loader.Section.Slot(name: "one", index: 1, version: 4)
            let bounds = try #require(Self.collect(version: 4, slot: slot, length: 2).first)
            #expect(unsafe bounds.imageAddress == UnsafeRawPointer(bitPattern: 0x1000))
            #expect(unsafe bounds.buffer.baseAddress == UnsafeRawPointer(bitPattern: 0x3000))
            #expect(unsafe bounds.buffer.count == 2)
        }

        @Test func `an image older than the slot, and an empty section, have no bounds`() {
            let slot = Linux.Loader.Section.Slot(name: "one", index: 1, version: 4)
            #expect(Self.collect(version: 3, slot: slot, length: 2).isEmpty)
            #expect(Self.collect(version: 4, slot: slot, length: 0).isEmpty)
        }
    }
#endif
