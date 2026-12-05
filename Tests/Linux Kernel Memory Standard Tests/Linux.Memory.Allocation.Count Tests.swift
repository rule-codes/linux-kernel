#if os(Linux)

    import Cardinal
    import Glibc
    import Linux_Kernel
    import Linux_Kernel_Memory_Standard
    import Testing

    enum `Linux.Memory.Allocation.Count Tests` {}

    extension `Linux.Memory.Allocation.Count Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
        }
    }

    @inline(never)
    private func keep<T>(_ value: T) -> T { value }

    extension `Linux.Memory.Allocation.Count Tests`.Test.Unit {
        @Test
        func `an empty body makes no allocation call`() {
            let count = Linux.Memory.Allocation.Count.measure {}
            #expect(count.calls == 0)
        }

        @Test
        func `every allocation entry point is counted, a freed block included`() {
            let count = Linux.Memory.Allocation.Count.measure {
                unsafe free(malloc(16))
                unsafe free(calloc(4, 8))
                unsafe free(realloc(malloc(8), 4096))
                var aligned: UnsafeMutableRawPointer?
                if unsafe posix_memalign(&aligned, 64, 128) == 0 { unsafe free(aligned) }
                unsafe free(aligned_alloc(64, 128))
            }
            #expect(count.calls == 6)
        }

        @Test
        func `an array kept past its body is counted`() {
            var kept: [Int] = []
            let count = Linux.Memory.Allocation.Count.measure {
                kept = keep([Int](repeating: 7, count: 64))
            }
            #expect(count.calls >= 1)
            #expect(kept.count == 64)
        }
    }

#endif
