#if os(Linux)

    public import Linux_Kernel
    import ISO_9945
    extension Linux.Kernel.Futex {

        public struct Wait: Sendable {}
    }

#endif
