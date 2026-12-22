#if os(Linux)

    public import ISO_9945_Kernel_File

    extension Linux.Process {

        package struct Memory: ~Copyable {
            @usableFromInline internal let descriptor: ISO.`9945`.Kernel.Descriptor

            package init(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
                let path = Linux.Process.path("/proc/", Swift::String(Int32(process)), "/mem")
                self.descriptor = try Linux.Process.open(path.view)
            }
        }
    }

    extension Linux.Process.Memory {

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
                } catch {
                    switch error.code {
                    case .EIO, .EFAULT: return 0
                    default: throw Linux.Process.Error(code: error.code)
                    }
                }
            }
        }
    }

#endif
