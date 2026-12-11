public import Cardinal
public import Linux_Kernel

#if os(Linux)
    import Linux_Kernel_Memory_Shims
#endif

extension Linux.Memory.Allocation {

    @frozen public struct Count: Sendable, Equatable {

        public let calls: Cardinal

        public init(calls: Cardinal = .zero) {
            self.calls = calls
        }
    }
}

extension Linux.Memory.Allocation.Count {

    public static func capture() -> Self {
        #if os(Linux)
            Self(calls: Cardinal(unsafe tracking_thread_counters().pointee.calls))
        #else
            Self()
        #endif
    }

    public static func measure<Failure: Swift.Error>(
        _ body: () throws(Failure) -> Void
    ) throws(Failure) -> Self {
        let before = capture()
        try body()
        let after = capture()
        return Self(calls: after.calls.subtract.saturating(before.calls))
    }
}
