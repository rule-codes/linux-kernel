#if os(Linux)

    public import Clock

    internal import ISO_9945_C_Library

    extension Clock.Continuous {

        public static var now: Instant {
            Instant(offset: Duration(reading: CLOCK_BOOTTIME))
        }
    }

#endif
