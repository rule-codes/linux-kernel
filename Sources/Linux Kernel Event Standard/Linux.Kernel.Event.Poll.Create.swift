#if os(Linux)

    public import Linux_Kernel
    import Error

    extension Linux.Kernel.Event.Poll {

        public enum Create {}
    }

#endif
