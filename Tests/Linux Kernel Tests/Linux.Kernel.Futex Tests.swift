#if os(Linux)

    import Linux_Kernel
    import Testing

    @Suite struct `Linux.Kernel.Futex Tests` {
        typealias Futex = Linux.Kernel.Futex

        @Test func `the options have the kernel's bits`() {
            #expect(Futex.Options.privateFlag.rawValue == 0x80)
            #expect(Futex.Options.clockRealtime.rawValue == 0x100)
        }

        @Test func `an entry has the layout of the kernel's futex_waitv`() {
            let entry = Futex.Wait.Entry(value: 1, address: 2, flags: 3)
            let words = withUnsafeBytes(of: entry) { bytes in
                unsafe Array(bytes.bindMemory(to: UInt64.self))
            }
            #expect(words == [1, 2, 3])
        }
    }

#endif
