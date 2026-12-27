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

        private static var refusedFiles: UInt { 1_048_577 }

        public func register(files: Span<Int32>) throws(Error) {
            try files.withUnsafeBufferPointer { pointer throws(Error) in
                try unsafe self.register(
                    opcode: .files.register,
                    argument: UnsafeMutableRawPointer(mutating: pointer.baseAddress),
                    count: UInt32(clamping: pointer.count)
                )
            }
        }

        public func register(emptyFiles count: File.Count) throws(Error) {
            let empty = [Int32](repeating: -1, count: Int(UInt32(clamping: min(UInt(count), Self.refusedFiles))))
            try self.register(files: empty.span)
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
