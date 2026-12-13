#if os(Linux)

    public import ISO_9945_Kernel_File

    extension Linux.Kernel.IO.Uring {

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: The kernel keeps the caller's memory pinned after this call returns, so a pointer is the point of the declaration.
        public func register(
            buffers: UnsafeBufferPointer<ISO.`9945`.Kernel.IO.Vector.Segment>
        ) throws(Error) {
            try unsafe self.register(
                opcode: .buffers.register,
                argument: UnsafeMutableRawPointer(mutating: buffers.baseAddress),
                count: UInt32(buffers.count)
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
