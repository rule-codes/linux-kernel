#if os(Linux)

    public import Random
    internal import Cardinal

    extension Random {

        /// Fills the buffer, resuming `getrandom(2)` after short reads and signal interruptions.
        public static func fill(
            _ buffer: UnsafeMutableRawBufferPointer
        ) throws(Error) {
            var filled = 0
            while filled < buffer.count {
                let remaining = unsafe UnsafeMutableRawBufferPointer(rebasing: buffer[filled...])
                let written: Int
                do throws(Linux.Kernel.Random.Error) {
                    written = Int(bitPattern: try unsafe Linux.Kernel.Random.getrandom(remaining))
                } catch {
                    switch error {
                    case .interrupted: continue
                    case .entropyNotReady: throw .entropyNotReady
                    case .systemError(let code): throw .systemError(code)
                    }
                }
                guard written > 0 else { throw .systemError(0) }
                filled += written
            }
        }
    }

#endif
