#if os(Linux)

    public import Random
    internal import Cardinal

    extension Random {

        public static func fill(
            _ bytes: inout MutableRawSpan
        ) throws(Error) {
            try bytes.withUnsafeMutableBytes { (buffer: UnsafeMutableRawBufferPointer) throws(Error) in
                try unsafe fill(buffer) { rest throws(Linux.Kernel.Random.Error) in
                    Int(bitPattern: try unsafe Linux.Kernel.Random.getrandom(rest))
                }
            }
        }

        @unsafe
        internal static func fill(
            _ buffer: UnsafeMutableRawBufferPointer,
            from source: (UnsafeMutableRawBufferPointer) throws(Linux.Kernel.Random.Error) -> Int
        ) throws(Error) {
            var rest = unsafe buffer
            while unsafe !rest.isEmpty {
                do throws(Linux.Kernel.Random.Error) {
                    let written = try unsafe source(rest)
                    guard written > 0 else { throw .systemError(0) }
                    unsafe rest = UnsafeMutableRawBufferPointer(rebasing: rest.dropFirst(written))
                } catch {
                    switch error {
                    case .interrupted: continue
                    case .entropyNotReady: throw .entropyNotReady
                    case .systemError(let code): throw .systemError(code)
                    }
                }
            }
        }
    }

#endif
