#if os(Linux)

    import Cardinal
    import Glibc
    import Linux_Kernel
    import Linux_Kernel_Memory_Standard
    import Synchronization
    import Standard_Library_Extensions_Test_Support
    import Testing

    enum `Linux.Kernel.Memory.Allocation.Count Tests` {}

    extension `Linux.Kernel.Memory.Allocation.Count Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
        }
    }

    @inline(never)
    private func keep<T>(_ value: T) -> T { value }

    let kept = Atomic<Int>(0)

    private let released = Atomic<Bool>(false)

    @inline(never)
    func keep(_ block: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
        kept.store(Int(bitPattern: block), ordering: .relaxed)
        return unsafe block
    }

    extension `Linux.Kernel.Memory.Allocation.Count Tests`.Test.Unit {
        @Test
        func `an empty body makes no allocation call`() {
            let count = Linux.Kernel.Memory.Allocation.Count.measure {}
            #expect(count == .init())
        }

        @Test
        func `every allocation entry point is counted, a freed block included`() {
            let count = Linux.Kernel.Memory.Allocation.Count.measure {
                unsafe free(keep(malloc(16)))
                unsafe free(keep(calloc(4, 8)))
                unsafe free(keep(realloc(keep(malloc(8)), 4096)))
                var aligned: UnsafeMutableRawPointer?
                if unsafe posix_memalign(&aligned, 64, 128) == 0 { unsafe free(keep(aligned)) }
                unsafe free(keep(aligned_alloc(64, 128)))
            }
            #expect(count == .init(calls: 6, bytes: 4408))
        }

        @Test
        func `the capacity of an array follows from its request and not from the free block it came from`() {
            let blocks = (0..<64).map { _ in unsafe Int(bitPattern: malloc(4104)) }
            for index in stride(from: 1, to: 64, by: 2) { unsafe free(UnsafeMutableRawPointer(bitPattern: blocks[index])) }
            let arrays = (0..<32).map { _ in
                var bytes: [UInt8] = []
                bytes.reserveCapacity(4088 - 32)
                return bytes
            }
            #expect(Set(arrays.map(\.capacity)) == [4088 - 32])
            for index in stride(from: 0, to: 64, by: 2) { unsafe free(UnsafeMutableRawPointer(bitPattern: blocks[index])) }
        }

        @Test
        func `an array kept past its body is counted`() {
            var kept: [Int] = []
            let count = Linux.Kernel.Memory.Allocation.Count.measure {
                kept = keep([Int](repeating: 7, count: 64))
            }
            #expect(count.calls >= 1)
            #expect(kept.count == 64)
        }

        @Test
        func `the bytes of an allocation are counted`() {
            let count = Linux.Kernel.Memory.Allocation.Count.measure {
                unsafe free(keep(malloc(4096)))
            }
            #expect(count.calls >= 1)
            #expect(count.bytes >= 4096)
        }

        @Test(.hang)
        func `an allocation on another thread is in capture and not in measure`() {
            let before = Linux.Kernel.Memory.Allocation.Count.capture()
            let count = Linux.Kernel.Memory.Allocation.Count.measure {
                released.store(false, ordering: .releasing)
                var thread = pthread_t()
                let created = unsafe pthread_create(
                    &thread,
                    nil,
                    { _ in
                        for _ in 0..<1000 {
                            unsafe free(keep(malloc(8192)))
                            unsafe free(keep(calloc(1, 8192)))
                            unsafe free(keep(realloc(nil, 8192)))
                        }
                        released.store(true, ordering: .releasing)
                        return nil
                    },
                    nil
                )
                precondition(created == 0)
                while !released.load(ordering: .acquiring) { sched_yield() }
                pthread_join(thread, nil)
            }
            let after = Linux.Kernel.Memory.Allocation.Count.capture()
            #expect(count.calls < 100)
            #expect(count.bytes < 8192)
            #expect(after.calls.subtract.saturating(before.calls) >= 3000)
        }
    }

#endif
