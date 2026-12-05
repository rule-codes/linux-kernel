public import Cardinal
public import Linux_Kernel

#if os(Linux)
    import Linux_Kernel_Memory_Shims
#endif

extension Linux.Memory.Allocation {

    /// A running count of the allocation calls one thread made: every `malloc`, `calloc`, `realloc`,
    /// `posix_memalign` and `aligned_alloc`, counted by the interposed allocator. A block that is allocated and freed
    /// again is counted. The count is the calling thread's own, so work on other threads is not in it.
    public struct Count: Sendable, Equatable {

        /// The number of allocation calls.
        public let calls: Cardinal

        public init(calls: Cardinal = .zero) {
            self.calls = calls
        }
    }
}

extension Linux.Memory.Allocation.Count {

    /// The calling thread's count since it started.
    public static func capture() -> Self {
        #if os(Linux)
            Self(calls: Cardinal(unsafe tracking_thread_counters().pointee.calls))
        #else
            Self()
        #endif
    }

    /// The allocation calls `body` made on the calling thread.
    public static func measure<Failure: Swift.Error>(
        _ body: () throws(Failure) -> Void
    ) throws(Failure) -> Self {
        let before = capture()
        try body()
        let after = capture()
        return Self(calls: after.calls.subtract.saturating(before.calls))
    }
}
