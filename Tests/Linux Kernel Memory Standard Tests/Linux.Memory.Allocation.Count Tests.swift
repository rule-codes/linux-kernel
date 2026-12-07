#if os(Linux)

    import Cardinal
    import Glibc
    import Linux_Kernel
    import Linux_Kernel_Memory_Standard
    import Synchronization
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

    /// The address of the last block `keep` was given.
    let kept = Atomic<Int>(0)

    /// Hands `block` back after storing its address, so a release build cannot see that a block is freed unused and
    /// remove its allocation. It is not generic, so calling it allocates no type metadata.
    @inline(never)
    func keep(_ block: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
        kept.store(Int(bitPattern: block), ordering: .relaxed)
        return unsafe block
    }

    extension `Linux.Memory.Allocation.Count Tests`.Test.Unit {
        @Test
        func `an empty body makes no allocation call`() {
            let count = Linux.Memory.Allocation.Count.measure {}
            #expect(count.calls == 0)
        }

        @Test
        func `every allocation entry point is counted, a freed block included`() {
            let count = Linux.Memory.Allocation.Count.measure {
                unsafe free(keep(malloc(16)))
                unsafe free(keep(calloc(4, 8)))
                unsafe free(keep(realloc(keep(malloc(8)), 4096)))
                var aligned: UnsafeMutableRawPointer?
                if unsafe posix_memalign(&aligned, 64, 128) == 0 { unsafe free(keep(aligned)) }
                unsafe free(keep(aligned_alloc(64, 128)))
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
