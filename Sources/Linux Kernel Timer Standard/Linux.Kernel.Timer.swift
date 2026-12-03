#if os(Linux)

    public import Linux_Kernel
    extension Linux.Kernel {

        public enum Timer: Sendable {}
    }

#endif
