#if os(Linux)

    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Swift::Duration {

        internal init(reading clock: clockid_t) {
            var time = timespec()
            unsafe clock_gettime(clock, &time)
            self.init(
                secondsComponent: Int64(time.tv_sec),
                attosecondsComponent: Int64(time.tv_nsec) &* 1_000_000_000
            )
        }
    }

#endif
