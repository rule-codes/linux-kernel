#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.Futex {

        public struct Wait: Sendable {}
    }

#endif
