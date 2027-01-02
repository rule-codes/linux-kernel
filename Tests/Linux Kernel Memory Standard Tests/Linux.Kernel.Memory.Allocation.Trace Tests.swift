#if os(Linux)

    import Cardinal
    import Glibc
    import Linux_Kernel
    import Linux_Kernel_Memory_Standard
    import Path
    import Testing

    private let tracedNamedAllocationLine: UInt = #line + 4

    @inline(never)
    private func tracedNamedAllocation() {
        unsafe free(keep(malloc(40)))
    }

    @inline(never)
    private func tracedShallowAllocation() {
        unsafe free(keep(malloc(56)))
    }

    @inline(never)
    private func tracedUncountedAllocation() {
        unsafe free(keep(malloc(72)))
    }

    private func named(_ name: String, in trace: Linux.Kernel.Memory.Allocation.Trace) -> [Linux.Kernel.Memory.Allocation.Trace.Call] {
        let frames = Linux.Kernel.Memory.Allocation.Trace.frames(trace.calls.flatMap(\.addresses))
        return trace.calls.filter { call in
            call.addresses.contains { frames[$0]?.symbol?.contains(name) == true }
        }
    }

    @Suite
    struct `Linux.Kernel.Memory.Allocation.Trace Tests` {
        @Test
        func `a function that no module exports is named, with each of its calls and its bytes`() throws {
            let trace = try #require(
                Linux.Kernel.Memory.Allocation.Trace.record(depth: Cardinal(32), capacity: Cardinal(4096)) {
                    for _ in 0..<3 { tracedNamedAllocation() }
                }
            )
            let calls = named("tracedNamedAllocation", in: trace)
            #expect(calls.map(\.bytes) == [Cardinal(40), Cardinal(40), Cardinal(40)])
            let innermost = try #require(calls.first?.addresses.first)
            let frame = Linux.Kernel.Memory.Allocation.Trace.frames([innermost])[innermost]
            #expect(frame?.symbol?.contains("tracedNamedAllocation") == true)
            #expect(frame?.file?.string == #filePath)
            #expect(frame?.line == Cardinal(tracedNamedAllocationLine))
        }

        @Test
        func `the depth bounds the addresses of a call`() throws {
            let trace = try #require(
                Linux.Kernel.Memory.Allocation.Trace.record(depth: .one, capacity: Cardinal(4096)) {
                    tracedShallowAllocation()
                }
            )
            #expect(trace.calls.allSatisfy { $0.addresses.count == 1 })
            #expect(named("tracedShallowAllocation", in: trace).count == 1)
        }

        @Test
        func `a recording changes no count`() {
            let plain = Linux.Kernel.Memory.Allocation.Count.measure { tracedUncountedAllocation() }
            var recorded = Linux.Kernel.Memory.Allocation.Count()
            _ = Linux.Kernel.Memory.Allocation.Trace.record(depth: Cardinal(32), capacity: Cardinal(4096)) {
                recorded = Linux.Kernel.Memory.Allocation.Count.measure { tracedUncountedAllocation() }
            }
            #expect(plain == recorded)
        }
    }

#endif
