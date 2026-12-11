#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Socket {

        @frozen public struct Transfer {}
    }

#endif
