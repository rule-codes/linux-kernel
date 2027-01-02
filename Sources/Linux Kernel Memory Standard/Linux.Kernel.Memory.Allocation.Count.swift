public import Cardinal
public import Linux_Kernel

#if os(Linux)
    import Linux_Kernel_Memory_Shims
#endif

extension Linux.Kernel.Memory.Allocation {

    @frozen public struct Count: Equatable {

        public let calls: Cardinal

        public let bytes: Cardinal

        public init(calls: Cardinal = .zero, bytes: Cardinal = .zero) {
            self.calls = calls
            self.bytes = bytes
        }
    }
}

extension Linux.Kernel.Memory.Allocation.Count {

    public static func capture() -> Self {
        #if os(Linux)
            Self(tracking_process())
        #else
            Self()
        #endif
    }

    public static func measure<Failure: Swift.Error>(
        _ body: () throws(Failure) -> Void
    ) throws(Failure) -> Self {
        let before = thread()
        try body()
        let after = thread()
        return Self(calls: after.calls.subtract.saturating(before.calls), bytes: after.bytes.subtract.saturating(before.bytes))
    }

    private static func thread() -> Self {
        #if os(Linux)
            Self(unsafe Linux.Kernel.Memory.Allocation.counters.pointee.called)
        #else
            Self()
        #endif
    }
}

#if os(Linux)
    extension Linux.Kernel.Memory.Allocation.Count {
        private init(_ count: tracking_call_count) {
            self.init(calls: Cardinal(UInt(count.calls)), bytes: Cardinal(UInt(count.bytes)))
        }
    }
#endif

extension Linux.Kernel.Memory.Allocation.Count: Swift.Hashable {}
