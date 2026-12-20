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

    let kept = Atomic<Int>(0)

    @inline(never)
    func keep(_ block: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
        kept.store(Int(bitPattern: block), ordering: .relaxed)
        return unsafe block
    }

    extension `Linux.Memory.Allocation.Count Tests`.Test.Unit {
        @Test
        func `an empty body makes no allocation call`() {
            var least = Cardinal.max
            for _ in 0..<200 {
                let count = Linux.Memory.Allocation.Count.measure {}
                if count.calls < least { least = count.calls }
            }
            #expect(least == 0)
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
            #expect(count.calls >= 6)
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

        @Test
        func `the bytes of an allocation are counted`() {
            let count = Linux.Memory.Allocation.Count.measure {
                unsafe free(keep(malloc(4096)))
            }
            #expect(count.calls >= 1)
            #expect(count.bytes >= 4096)
        }

        @Test(.timeLimit(.minutes(1)))
        func `an allocation made on another thread is counted, with its bytes`() {
            let count = Linux.Memory.Allocation.Count.measure {
                var thread = pthread_t()
                let created = unsafe pthread_create(
                    &thread,
                    nil,
                    { _ in
                        unsafe free(keep(malloc(8192)))
                        return nil
                    },
                    nil
                )
                #expect(created == 0)
                pthread_join(thread, nil)
            }
            #expect(count.calls >= 1)
            #expect(count.bytes >= 8192)
        }
    }

#endif
