#if os(Linux)
    import Clock
    import Linux_Kernel
    import Testing

    #if canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #endif

    extension Clock.Suspending {
        @Suite struct Test {
            @Suite struct Unit {}
        }
    }

    extension Clock.Suspending.Test.Unit {
        @Test(.timeLimit(.minutes(1)))
        func `now lies between two direct readings of CLOCK_MONOTONIC`() {
            let before = Self.reading()
            let now = Clock.Suspending.now
            let after = Self.reading()
            #expect(now.offset >= before)
            #expect(now.offset <= after)
        }

        static func reading() -> Duration {
            var ts = timespec()
            unsafe clock_gettime(CLOCK_MONOTONIC, &ts)
            return .seconds(ts.tv_sec) + .nanoseconds(ts.tv_nsec)
        }
    }
#endif
