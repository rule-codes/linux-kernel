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
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
        var mappings: [Linux.Process.Mapping] = []
        mappings.reserveCapacity(lines.count)
        for (offset, line) in lines.enumerated() {
            if line.isEmpty { continue }
            guard let mapping = Linux.Process.Mapping(line) else {
                throw .malformed(line: offset + 1)
            }
            mappings.append(mapping)
        }
        self.init(mappings)
    }
}

#if os(Linux)

    extension Linux.Process.Map {

        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
            try self.init(parsing: try Linux.Process.text(at: "/proc/\(process.rawValue)/maps"))
        }
    }

    extension Linux.Process {

        package static func text(at path: Path) throws(Linux.Process.Error) -> Swift::String {
            let descriptor = try Linux.Process.open(path)

            let size = 1 << 16
            var bytes: [UInt8] = []
            bytes.reserveCapacity(size)
            let chunk = UnsafeMutableRawBufferPointer.allocate(byteCount: size, alignment: 8)
            defer { unsafe chunk.deallocate() }
            while true {
                let count: Int
                do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                    count = Int(bitPattern: try unsafe ISO.`9945`.Kernel.IO.Read.read(descriptor, into: chunk))
                } catch  where error.code.isInterrupted {
                    continue
                } catch {
                    throw Linux.Process.Error(code: error.code)
                }
                if count == 0 { break }
                unsafe bytes.append(contentsOf: UnsafeRawBufferPointer(rebasing: chunk[..<count]))
            }
            return Swift::String(decoding: bytes, as: UTF8.self)
        }

        package static func open(
            _ path: Path
        ) throws(Linux.Process.Error) -> ISO.`9945`.Kernel.Descriptor {
            do throws(ISO.`9945`.Kernel.File.Open.Error) {
                return try ISO.`9945`.Kernel.File.Open.open(
                    path: path.view,
                    mode: .read,
                    permissions: .standard,
                    options: [.execClose]
                )
            } catch {
                switch error {
                case .path: throw .missing
                case .handle(let handle): throw .platform(Error::Error(code: handle.code))
                case .platform(let platform): throw Linux.Process.Error(code: platform.code)
                }
            }
        }
    }

#endif
