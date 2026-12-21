#if os(Linux)
    import Clock
    import Linux_Kernel
    import Testing

    #if canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #endif

    extension Clock.Continuous {
        @Suite struct Test {
            @Suite struct Unit {}
        }
    }

    extension Clock.Continuous.Test.Unit {
        @Test(.timeLimit(.minutes(1)))
        func `now lies between two direct readings of CLOCK_BOOTTIME`() {
            let before = Self.reading()
            let now = Clock.Continuous.now
            let after = Self.reading()
            #expect(now.offset >= before)
            #expect(now.offset <= after)
        }

        static func reading() -> Duration {
            var ts = timespec()
            unsafe clock_gettime(CLOCK_BOOTTIME, &ts)
            return .seconds(ts.tv_sec) + .nanoseconds(ts.tv_nsec)
        }
    }
#endif
