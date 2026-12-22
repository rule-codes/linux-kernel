#if os(Linux)

    import ISO_9945
    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.IO.Uring.Poll {

        @frozen public enum Trigger: Hashable {

            case edge

            case level
        }
    }

#endif
