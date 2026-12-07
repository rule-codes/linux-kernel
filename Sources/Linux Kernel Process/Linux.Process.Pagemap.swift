#if os(Linux)

    public import ISO_9945_Kernel_File

    extension Linux.Process {

        /// Reads `/proc/<pid>/pagemap`: one 64-bit entry per virtual page. The file is closed when the reader ends.
        package struct Pagemap: ~Copyable {
            private let descriptor: ISO.`9945`.Kernel.Descriptor

            /// Opens `/proc/<pid>/pagemap` of the process for reading.
            ///
            /// - Throws: `.denied` when the caller may not read the process, `.missing` when there is no such process.
            package init(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
                self.descriptor = try Linux.Process.open("/proc/\(process.rawValue)/pagemap")
            }
        }
    }

    extension Linux.Process.Pagemap {

        /// Appends the runs of guard pages in `range` to `runs`, in address order.
        ///
        /// A guard page installed with `madvise(MADV_GUARD_INSTALL)` stays inside its mapping, so
        /// `/proc/<pid>/maps` does not show it. A kernel older than 6.14 marks no page, and a range
        /// whose entries cannot be read gives no runs.
        package borrowing func guards(
            in range: Range<UInt>,
            page: UInt,
            into runs: inout [Range<UInt>]
        ) throws(Linux.Process.Error) {
            /// The bit of an entry that marks a guard region installed with
            /// `madvise(MADV_GUARD_INSTALL)`, Linux 6.14 and later.
            let marked: UInt64 = 1 << 58
            var start: UInt? = nil
            var address = range.lowerBound
            let capacity = 4096
            let entries = UnsafeMutableRawBufferPointer.allocate(byteCount: capacity * 8, alignment: 8)
            defer { unsafe entries.deallocate() }

            while address < range.upperBound {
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
                } catch  where error.code == .EIO || error.code == .EFAULT || error.code == .EINVAL {
                    break
                } catch {
                    throw Linux.Process.Error(code: error.code)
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
