#if os(Linux)

    public import Linux_Kernel
    import ISO_9945
    import Error
    import Memory
    import Path

    extension Linux.Kernel {

        public struct Futex: Sendable {}
    }

#endif
