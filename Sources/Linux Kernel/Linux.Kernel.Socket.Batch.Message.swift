#if os(Linux)
    public import Cardinal
    public import ISO_9945_Kernel_Socket

    extension Linux.Kernel.Socket.Batch {

        @safe
        public struct Message {

            public var header: ISO.`9945`.Kernel.Socket.Message.Header

            internal var transferred: UInt32

            public init(header: ISO.`9945`.Kernel.Socket.Message.Header) {
                self.header = header
                self.transferred = 0
            }
        }
    }

    extension Linux.Kernel.Socket.Batch.Message {

        public var length: Cardinal {
            Cardinal(UInt(transferred))
        }
    }
#endif
