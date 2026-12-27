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
            try unsafe Self.guards(in: range, page: page, into: &runs) { offset, buffer throws(Linux.Process.Error) in
                try Linux.Process.mapped { () throws(ISO.`9945`.Kernel.IO.Read.Error) in
                    try unsafe ISO.`9945`.Kernel.IO.Read.pread(descriptor, into: buffer, at: offset)
                }
            }
        }

        internal static func guards(
            in range: Range<UInt>,
            page: UInt,
            into runs: inout [Range<UInt>],
            read: (ISO.`9945`.Kernel.File.Offset, UnsafeMutableRawBufferPointer) throws(Linux.Process.Error) -> Cardinal
        ) throws(Linux.Process.Error) {
            guard page >= 4096 else { return }
            let marked: UInt64 = 1 << 58
            var start: UInt? = nil
            var address = range.lowerBound
            var entries = [UInt64](repeating: 0, count: 4096)

            func close() {
                guard let first = start else { return }
                runs.append(first..<address)
                start = nil
            }

            while address < range.upperBound {
                let wanted = Int(clamping: min(4096, (range.upperBound &- address) / page))
                let offset = ISO.`9945`.Kernel.File.Offset(Int64(bitPattern: UInt64(address / page) &* 8))
                var span = entries.mutableSpan
                let bytes = try span.withUnsafeMutableBytes { buffer throws(Linux.Process.Error) in
                    try unsafe read(offset, UnsafeMutableRawBufferPointer(rebasing: buffer.prefix(wanted &* 8)))
                }
                let count = Int(clamping: bytes) / 8
                guard count > 0 else { break }

                for entry in entries.prefix(count) {
                    if entry & marked != 0 {
                        if start == nil { start = address }
                    } else {
                        close()
                    }
                    address &+= page
                }
            }
            close()
        }
    }

#endif
