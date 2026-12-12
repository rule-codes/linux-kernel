#if os(Linux)

    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension Linux.Kernel {

        internal enum Sysfs {}
    }

    extension Linux.Kernel.Sysfs {

        internal static func line(at path: Path) -> Line? {
            guard !path.overflowed else { return nil }
            let descriptor = path.bytes.span.withUnsafeBufferPointer { pointer in
                guard let base = pointer.baseAddress else { return Int32(-1) }
                return unsafe open(base, O_RDONLY)
            }
            guard descriptor >= 0 else { return nil }
            defer { close(descriptor) }

            var line = Line()
            let count: Int
            do {
                var span = line.bytes.mutableSpan
                count = span.withUnsafeMutableBufferPointer { pointer in
                    unsafe read(descriptor, pointer.baseAddress, pointer.count)
                }
            }
            guard count > 0 else { return nil }
            line.end = count
            line.trim()
            return line
        }
    }

#endif
