#if os(Linux)

    import ISO_9945_C_Library
    import Linux_Kernel
    import Testing

    extension Linux.Kernel.Thread.ID {
        @Suite struct Test {}
    }

    extension Linux.Kernel.Thread.ID.Test {
        @Test func `the current thread is one of this process`() {
            let id = Linux.Kernel.Thread.ID.current
            #expect(unsafe access("/proc/self/task/\(id.rawValue)", F_OK) == 0)
        }

        @Test func `an identifier describes itself by its number`() {
            #expect(Linux.Kernel.Thread.ID(rawValue: 42).description == "tid(42)")
        }
    }

#endif
