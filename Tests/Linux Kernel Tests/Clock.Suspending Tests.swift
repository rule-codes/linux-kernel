#if os(Linux)
    import Clock
    import Linux_Kernel
    import Linux_Kernel_Reference_Shims
    import Standard_Library_Extensions_Test_Support
    import Testing

    import ISO_9945_C_Library

    extension Clock.Suspending {
        @Suite struct Test {
            @Suite struct Unit {}
        }
    }

    extension Clock.Suspending.Test.Unit {
        @Test(.hang)
        func `now lies between two direct readings of CLOCK_MONOTONIC`() {
            let before = Self.reading()
            let now = Clock.Suspending.now
            let after = Self.reading()
            #expect(now.offset >= before)
            #expect(now.offset <= after)
        }

        static func reading() -> Duration {
            .nanoseconds(swift_linux_clock_nanoseconds(CLOCK_MONOTONIC))
        }
    }
#endif
