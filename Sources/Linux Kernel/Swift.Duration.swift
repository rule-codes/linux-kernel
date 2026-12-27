#if os(Linux)

    internal import Linux_Kernel_Shims

    extension Swift::Duration {

        internal init(reading clock: Int32) {
            self = .nanoseconds(swift_clock_nanoseconds(clock))
        }
    }

#endif
