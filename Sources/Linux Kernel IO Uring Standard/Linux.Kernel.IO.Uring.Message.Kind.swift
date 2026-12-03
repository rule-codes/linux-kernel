#if os(Linux)

    public import Linux_Kernel
    public import Linux_Kernel_IO_Standard
    import ISO_9945
    extension Linux.Kernel.IO.Uring.Message {

        public enum Kind: UInt32, Sendable {

            case data = 0

            case sendDescriptor = 1
        }
    }

#endif
