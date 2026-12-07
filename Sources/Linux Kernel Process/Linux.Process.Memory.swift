#if os(Linux)

    public import ISO_9945_Kernel_File

    extension Linux.Process {

        /// Reads the bytes of a process through `/proc/<pid>/mem`. The file is closed when the reader ends.
        package struct Memory: ~Copyable {
            private let descriptor: ISO.`9945`.Kernel.Descriptor

            /// Opens `/proc/<pid>/mem` of the process for reading.
            ///
            /// - Throws: `.denied` when the caller may not read the process, `.missing` when there is no such process.
            package init(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
                self.descriptor = try Linux.Process.open("/proc/\(process.rawValue)/mem")
            }
        }
    }

    extension Linux.Process.Memory {

        /// Reads the bytes of the process that start at `address` into `buffer`.
        ///
        /// - Returns: The number of bytes read. It is less than the buffer's size when the readable
        ///   memory ends first, and zero when nothing readable is at `address` (no mapping, a guard
        ///   page) or the process has ended.
        package borrowing func read(
            at address: UInt,
            into buffer: UnsafeMutableRawBufferPointer
        ) throws(Linux.Process.Error) -> Cardinal {
            while true {
                do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                    return try unsafe ISO.`9945`.Kernel.IO.Read.pread(
                        descriptor,
                        into: buffer,
                        at: ISO.`9945`.Kernel.File.Offset(Int64(bitPattern: UInt64(address)))
                    )
                } catch  where error.code.isInterrupted {
                    continue
                } catch  where error.code == .EIO || error.code == .EFAULT {
                    return 0
                } catch {
                    throw Linux.Process.Error(code: error.code)
                }
            }
        }
    }

#endif
