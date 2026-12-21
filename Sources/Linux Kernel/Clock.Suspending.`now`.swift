#if os(Linux)

    public import Clock

    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension Clock.Suspending {

        public static var now: Instant {
            var ts = timespec()
            unsafe clock_gettime(CLOCK_MONOTONIC, &ts)
            let ns = UInt64(ts.tv_sec) * 1_000_000_000 + UInt64(ts.tv_nsec)
            return Instant(offset: .nanoseconds(ns))
        }
    }

#endif
