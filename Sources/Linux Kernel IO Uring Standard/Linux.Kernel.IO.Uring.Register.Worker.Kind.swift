#if os(Linux)

    public import Linux_Kernel
    public import Linux_Kernel_IO_Standard
    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register.Worker {

        public enum Kind: UInt32, Sendable {

            case bound = 0

            case unbound = 1
        }
    }

#endif
