#if os(Linux)

    public import Clock

    internal import ISO_9945_C_Library

    extension Clock.Suspending {

        public static var now: Instant {
            Instant(offset: Duration(reading: CLOCK_MONOTONIC))
        }
    }

#endif
