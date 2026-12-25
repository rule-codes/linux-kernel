#if os(Linux)

    @_spi(Syscall) public import ISO_9945

    extension Linux.Kernel.IO.Uring {

        public func unregisterEventfd() throws(Error) {
            try unsafe self.register(
                opcode: .eventfd.unregister,
                argument: nil,
                count: 0
            )
        }

        public func register(files: Span<Int32>) throws(Error) {
            try files.withUnsafeBufferPointer { pointer throws(Error) in
                try unsafe self.register(
                    opcode: .files.register,
                    argument: UnsafeMutableRawPointer(mutating: pointer.baseAddress),
                    count: UInt32(pointer.count)
                )
            }
        }

        public func register(emptyFiles count: File.Count) throws(Error) {
            let slots = [Int32](repeating: -1, count: Int(bitPattern: count))
            try self.register(files: slots.span)
        }

        public func unregisterFiles() throws(Error) {
            try unsafe self.register(
                opcode: .files.unregister,
                argument: nil,
                count: 0
            )
        }
    }

#endif
