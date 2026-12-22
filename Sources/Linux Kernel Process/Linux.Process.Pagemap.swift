#if os(Linux)

    public import ISO_9945_Kernel_File

    extension Linux.Process {

        package struct Pagemap: ~Copyable {
            @usableFromInline internal let descriptor: ISO.`9945`.Kernel.Descriptor

            package init(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
                let path = Linux.Process.path("/proc/", Swift::String(Int32(process)), "/pagemap")
                self.descriptor = try Linux.Process.open(path.view)
            }
        }
    }

    extension Linux.Process.Pagemap {

        package borrowing func guards(
            in range: Range<UInt>,
            page: UInt,
            into runs: inout [Range<UInt>]
        ) throws(Linux.Process.Error) {
            let marked: UInt64 = 1 << 58
            var start: UInt? = nil
            var address = range.lowerBound
            let capacity = 4096
            let entries = UnsafeMutableRawBufferPointer.allocate(byteCount: capacity * 8, alignment: 8)
            defer { unsafe entries.deallocate() }

            reading: while address < range.upperBound {
                let wanted = min(capacity, Int((range.upperBound - address) / page))
                guard wanted > 0 else { break }
                let offset = ISO.`9945`.Kernel.File.Offset(Int64(bitPattern: UInt64(address / page) * 8))
                let count: Int
                do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                    count = Int(
                        clamping: try unsafe ISO.`9945`.Kernel.IO.Read.pread(
                            descriptor,
                            into: UnsafeMutableRawBufferPointer(rebasing: entries[..<(wanted * 8)]),
                            at: offset
                        )
                    )
                } catch  where error.code.isInterrupted {
                    continue
                } catch {
                    switch error.code {
                    case .EIO, .EFAULT, .EINVAL: break reading
                    default: throw Linux.Process.Error(code: error.code)
                    }
                }
                let read = count / 8
                guard read > 0 else { break }

                for byteOffset in stride(from: 0, to: read * 8, by: 8) {
                    let entry = unsafe entries.load(fromByteOffset: byteOffset, as: UInt64.self)
                    if entry & marked != 0 {
                        if start == nil { start = address }
                    } else if let first = start {
                        runs.append(first..<address)
                        start = nil
                    }
                    address += page
                }
            }
            if let first = start {
                runs.append(first..<address)
            }
        }
    }

#endif
