#if os(Linux)
    import Glibc
    import Path
    import Testing

    struct Files: ~Copyable {
        let path: Path
        private let names: [String]

        init(_ files: KeyValuePairs<String, String>) throws {
            var template = Array("/tmp/linux-kernel-groups-XXXXXX".utf8CString)
            let made = template.withUnsafeMutableBufferPointer { unsafe mkdtemp($0.baseAddress!) != nil }
            try #require(made)
            let folder = String(decoding: template.dropLast().map(UInt8.init(bitPattern:)), as: UTF8.self)
            let path = try Path(validating: folder)
            for (name, text) in files {
                let file = unsafe try #require(fopen("\(folder)/\(name)", "w"))
                unsafe fputs(text, file)
                unsafe fclose(file)
            }
            self.path = path
            self.names = files.map { "\(folder)/\($0.key)" }
        }

        deinit {
            for name in names { unsafe unlink(name) }
            unsafe rmdir(path.string)
        }
    }
#endif
