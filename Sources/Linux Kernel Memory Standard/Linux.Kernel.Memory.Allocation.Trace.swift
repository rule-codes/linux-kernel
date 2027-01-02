public import Cardinal
public import Linux_Kernel

#if os(Linux)
    import Linux_Kernel_Memory_Shims
#endif

extension Linux.Kernel.Memory.Allocation {

    public struct Trace: Equatable, Sendable {

        public let calls: [Call]

        public let lost: Cardinal

        public init(calls: [Call] = [], lost: Cardinal = .zero) {
            self.calls = calls
            self.lost = lost
        }
    }
}

extension Linux.Kernel.Memory.Allocation.Trace {

    public static func record<Failure: Swift.Error>(
        depth: Cardinal,
        capacity: Cardinal,
        _ body: () throws(Failure) -> Void
    ) throws(Failure) -> Self? {
        #if os(Linux)
            guard let trace = unsafe allocation_trace_start(Int(clamping: depth), Int(clamping: capacity))
            else { return nil }
            defer { unsafe allocation_trace_free(trace) }
            do {
                defer { unsafe allocation_trace_stop(trace) }
                try body()
            }
            return unrecorded { unsafe Self(reading: trace) }
        #else
            return nil
        #endif
    }

    public static func unrecorded<Value>(_ body: () -> Value) -> Value {
        #if os(Linux)
            let paused = allocation_trace_pause(1)
            defer { _ = allocation_trace_pause(paused) }
        #endif
        return body()
    }

    #if os(Linux)
        private init(reading trace: OpaquePointer) {
            var calls: [Call] = []
            let count = unsafe allocation_trace_count(trace)
            calls.reserveCapacity(count)
            for index in stride(from: 0, to: count, by: 1) {
                var length = 0
                var size = 0
                let frames = unsafe allocation_trace_call(trace, index, &length, &size)
                calls.append(
                    Call(
                        addresses: unsafe Array(UnsafeBufferPointer(start: frames, count: length)),
                        bytes: Cardinal(UInt(bitPattern: size))
                    )
                )
            }
            self.init(calls: calls, lost: Cardinal(UInt(bitPattern: unsafe allocation_trace_lost(trace))))
        }
    #endif
}

extension Linux.Kernel.Memory.Allocation.Trace: Swift.Hashable {}
