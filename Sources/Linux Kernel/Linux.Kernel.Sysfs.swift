#if os(Linux)

    internal import ISO_9945_C_Library

    extension Linux.Kernel {

        internal enum Sysfs {}
    }

    extension Linux.Kernel.Sysfs {

        internal static func line(at path: Path) -> Line? {
            guard !path.overflowed else { return nil }
            let descriptor = withUnsafePointer(to: path.bytes) { pointer in
                unsafe open(UnsafeRawPointer(pointer).assumingMemoryBound(to: CChar.self), O_RDONLY)
            }
            guard descriptor >= 0 else { return nil }
            defer { close(descriptor) }

            var line = Line()
            var span = line.bytes.mutableSpan
            let count = span.withUnsafeMutableBufferPointer { pointer in
                unsafe read(descriptor, pointer.baseAddress, pointer.count)
            }
            guard count > 0 else { return nil }
            line.count = count
            return line
        }
    }

#endif
