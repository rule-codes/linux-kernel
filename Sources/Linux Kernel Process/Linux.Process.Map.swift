#if os(Linux)
    public import ISO_9945_Kernel_File
#endif

extension Linux.Process {

    /// The mappings of a process, in the order `/proc/<pid>/maps` lists them (by address).
    public struct Map: Sendable, Hashable {
        public var mappings: [Mapping]

        public init(_ mappings: [Mapping] = []) {
            self.mappings = mappings
        }
    }
}

extension Linux.Process.Map {

    /// Parses the text of a `/proc/<pid>/maps` file.
    ///
    /// - Throws: `.malformed(line:)` for the first line that is not a mapping. Empty lines are skipped.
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

        /// Reads `/proc/<pid>/maps` of the process.
        ///
        /// - Throws: `.denied` when the caller may not read the process, `.missing` when there is no such process.
        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
            let descriptor = try Linux.Process.open("/proc/\(process.rawValue)/maps")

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

            try self.init(parsing: Swift::String(decoding: bytes, as: UTF8.self))
        }
    }

    extension Linux.Process {

        /// Opens a file under `/proc` for reading, closed on exec.
        package static func open(
            _ path: Swift::String
        ) throws(Linux.Process.Error) -> ISO.`9945`.Kernel.Descriptor {
            do throws(Path.String.Error<ISO.`9945`.Kernel.File.Open.Error>) {
                return try Path.scope(path) {
                    (path: borrowing Path.Borrowed) throws(ISO.`9945`.Kernel.File.Open.Error) in
                    try ISO.`9945`.Kernel.File.Open.open(
                        path: path,
                        mode: .read,
                        options: [.execClose],
                        permissions: .standard
                    )
                }
            } catch {
                switch error {
                case .conversion, .body(.path): throw .missing
                case .body(.handle(let handle)): throw .platform(Error::Error(code: handle.code))
                case .body(.platform(let platform)): throw Linux.Process.Error(code: platform.code)
                }
            }
        }
    }

#endif
