#if os(Linux)

    import Linux_Kernel
    import Testing

    extension Linux.Kernel.IO.Uring.Test.Unit {
        @Test func `isSupported returns a Bool`() {
            let result: Bool = Linux.Kernel.IO.Uring.isSupported

            _ = result
        }

        @Test func `isSupported is stable across calls`() {
            let first = Linux.Kernel.IO.Uring.isSupported
            let second = Linux.Kernel.IO.Uring.isSupported
            #expect(first == second)
        }
    }

#endif
