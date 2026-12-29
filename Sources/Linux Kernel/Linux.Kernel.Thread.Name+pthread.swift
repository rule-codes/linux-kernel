#if os(Linux) || os(Android)

    public import ISO_9945_Kernel_Thread

    internal import Linux_Kernel_Shims

    extension Linux.Kernel.Thread.Name {

        public init(
            of thread: ISO.`9945`.Kernel.Thread.Handle.Identity
        ) throws(Linux.Kernel.Thread.Name.Error) {
            var buffer = InlineArray<16, CChar>(repeating: 0)
            var span = buffer.mutableSpan
            let result = span.withUnsafeMutableBufferPointer { pointer in
                unsafe swift_pthread_getname(thread.bitPattern, pointer.baseAddress, pointer.count)
            }
            guard result == 0 else { throw .platform(.posix(result)) }
            var storage = InlineArray<15, UInt8>(repeating: 0)
            var count = 0
            while count < 15, buffer[count] != 0 {
                storage[count] = UInt8(bitPattern: buffer[count])
                count += 1
            }
            self.init(storage: storage, count: count)
        }
    }

#endif
