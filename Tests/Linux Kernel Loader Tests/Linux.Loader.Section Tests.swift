#if Loader && os(Linux)
    import Linux_Kernel
    import Linux_Kernel_Loader
    import Loader
    import Testing

    @Suite struct `Linux.Loader.Section Tests` {
        @Test func `the type metadata of every loaded image is found, and lies in memory`() {
            let sections = Linux.Loader.Section.all(.swift.types)
            #expect(!sections.isEmpty)
            #expect(sections.allSatisfy { $0.span.byteCount > 0 })
        }

        @Test func `a section this platform does not have has no bounds`() {
            #expect(Linux.Loader.Section.all(.swift.fallbackTests).isEmpty)
        }
    }
#endif
