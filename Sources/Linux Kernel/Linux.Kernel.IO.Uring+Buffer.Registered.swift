#if os(Linux)

    public import ISO_9945_Kernel_File

    extension Linux.Kernel.IO.Uring {

        @unsafe
        public func register(
            buffers: UnsafeBufferPointer<ISO.`9945`.Kernel.IO.Vector.Segment>
        ) throws(Error) {
            try unsafe self.register(
                opcode: .buffers.register,
                argument: UnsafeMutableRawPointer(mutating: buffers.baseAddress),
                count: UInt32(clamping: buffers.count)
            )
        }

        public func unregisterBuffers() throws(Error) {
            try unsafe self.register(
                opcode: .buffers.unregister,
                argument: nil,
                count: 0
            )
        }
    }

#endif
