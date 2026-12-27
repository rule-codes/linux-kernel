#if os(Linux)
    public import ISO_9945_Kernel_File
#endif

extension Linux.Process {

    @frozen public struct Map: Sendable, Hashable {
        public var mappings: [Mapping]

        public init(_ mappings: [Mapping] = []) {
            self.mappings = mappings
        }
    }
}

extension Linux.Process.Map {

    public init(parsing text: some StringProtocol) throws(Linux.Process.Error) {
        try self.init(utf8: text.utf8)
    }

    private init(utf8 text: some Swift.Collection<UInt8>) throws(Linux.Process.Error) {
        var mappings: [Linux.Process.Mapping] = []
        var rest = text.dropFirst(0)
        var number = 0
        while !rest.isEmpty {
            let line = rest.part(before: UInt8(ascii: "\n"))
            number += 1
            if line.isEmpty { continue }
            guard let mapping = Linux.Process.Mapping(utf8: line) else { throw .malformed(line: number) }
            if mappings.isEmpty { mappings.reserveCapacity(text.count { $0 == UInt8(ascii: "\n") } + 1) }
            mappings.append(mapping)
        }
        self.init(mappings)
    }
}

#if os(Linux)

    extension Linux.Process.Map {

        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
            let path = Linux.Process.path("/proc/", Swift::String(Int32(process)), "/maps")
            self = try unsafe Linux.Process.read(at: path.view) { bytes throws(Linux.Process.Error) in
                try unsafe Self(utf8: bytes)
            }
        }
    }

    extension Linux.Process {

        package static func text(at path: Path) throws(Linux.Process.Error) -> Swift::String {
            try unsafe read(at: path.view) { bytes in unsafe Swift::String(decoding: bytes, as: UTF8.self) }
        }

        package static func path(
            _ first: Swift::String,
            _ second: Swift::String,
            _ third: Swift::String = ""
        ) -> Path.Small<64> {
            let count = first.utf8.count + second.utf8.count + third.utf8.count
            return unsafe Path.Small<64>(count: Cardinal(UInt(count))) { base in
                var next = unsafe base
                for part in first.utf8 {
                    unsafe next.initialize(to: part)
                    unsafe next += 1
                }
                for part in second.utf8 {
                    unsafe next.initialize(to: part)
                    unsafe next += 1
                }
                for part in third.utf8 {
                    unsafe next.initialize(to: part)
                    unsafe next += 1
                }
            }
        }

        package static func read<Result>(
            at path: borrowing Path.Borrowed,
            _ body: (UnsafeBufferPointer<UInt8>) throws(Linux.Process.Error) -> Result
        ) throws(Linux.Process.Error) -> Result {
            let descriptor = try Linux.Process.open(path)
            var storage = InlineArray<16384, UInt8>(repeating: 0)
            var span = storage.mutableSpan
            return try span.withUnsafeMutableBufferPointer { buffer throws(Linux.Process.Error) in
                var count = try unsafe fill(buffer, from: descriptor)
                if count < buffer.count {
                    return try unsafe body(UnsafeBufferPointer(rebasing: buffer[..<count]))
                }
                var bytes: [UInt8] = []
                bytes.reserveCapacity(buffer.count * 4)
                while count > 0 {
                    unsafe bytes.append(contentsOf: buffer.prefix(count))
                    count = try unsafe fill(buffer, from: descriptor)
                }
                return try bytes.withUnsafeBufferPointer { all throws(Linux.Process.Error) in try unsafe body(all) }
            }
        }

        private static func fill(
            _ buffer: UnsafeMutableBufferPointer<UInt8>,
            from descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Linux.Process.Error) -> Int {
            var filled = 0
            while filled < buffer.count {
                let count: Int
                do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                    count = Int(
                        bitPattern: try uninterrupted { () throws(ISO.`9945`.Kernel.IO.Read.Error) in
                            try unsafe ISO.`9945`.Kernel.IO.Read.read(
                                descriptor,
                                into: UnsafeMutableRawBufferPointer(UnsafeMutableBufferPointer(rebasing: buffer[filled...]))
                            )
                        }
                    )
                } catch {
                    throw Linux.Process.Error(code: error.code)
                }
                if count == 0 { break }
                filled &+= count
            }
            return filled
        }

        internal static func uninterrupted(
            _ read: () throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal
        ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
            while true {
                do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                    return try read()
                } catch  where error.code.isInterrupted {
                    continue
                }
            }
        }

        internal static func mapped(
            _ read: () throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal
        ) throws(Linux.Process.Error) -> Cardinal {
            do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                return try uninterrupted(read)
            } catch {
                switch error.code {
                case .EIO, .EFAULT: return 0
                default: throw Linux.Process.Error(code: error.code)
                }
            }
        }

        package static func open(
            _ path: borrowing Path.Borrowed
        ) throws(Linux.Process.Error) -> ISO.`9945`.Kernel.Descriptor {
            do throws(ISO.`9945`.Kernel.File.Open.Error) {
                return try ISO.`9945`.Kernel.File.Open.open(
                    path: path,
                    mode: .read,
                    permissions: .standard,
                    options: [.execClose]
                )
            } catch {
                throw Linux.Process.Error(error)
            }
        }
    }

#endif
