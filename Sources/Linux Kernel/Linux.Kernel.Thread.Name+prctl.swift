#if os(Linux) || os(Android)

    import Error

    internal import Linux_Kernel_Shims

    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #elseif canImport(Bionic)
        internal import Bionic
    #endif

    extension Linux.Kernel.Thread.Name {

        public static func current() throws(Linux.Kernel.Thread.Name.Error) -> Self {
            var buffer = InlineArray<16, CChar>(repeating: 0)
            var span = buffer.mutableSpan
            let result = span.withUnsafeMutableBufferPointer { pointer in
                unsafe swift_prctl_get_name(pointer.baseAddress)
            }
            guard result == 0 else { throw .platform(.posix(errno)) }
            var storage = InlineArray<15, UInt8>(repeating: 0)
            var count = 0
            while count < capacity, buffer[count] != 0 {
                storage[count] = UInt8(bitPattern: buffer[count])
                count += 1
            }
            return Self(storage: storage, count: count)
        }

        public static func set(_ name: Self) throws(Linux.Kernel.Thread.Name.Error) {
            var buffer = InlineArray<16, CChar>(repeating: 0)
            for index in 0..<name.count {
                buffer[index] = CChar(bitPattern: name.storage[index])
            }
            let span = buffer.span
            let result = span.withUnsafeBufferPointer { pointer in
                unsafe swift_prctl_set_name(pointer.baseAddress)
            }
            guard result == 0 else { throw .platform(.posix(errno)) }
        }
    }

#endif
