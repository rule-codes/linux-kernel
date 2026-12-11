#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Opcode.Ring {

        @frozen public struct Command {}
    }

#endif
