#if os(Linux)
    import ISO_9945_C_Library
    @_spi(Syscall) import ISO_9945
    import Testing

    struct Directory: ~Copyable {
        let path: String

        init() throws {
            var template = Array("/tmp/linux-kernel-tests-XXXXXX".utf8CString)
            let made = template.withUnsafeMutableBufferPointer { unsafe mkdtemp($0.baseAddress!) != nil }
            try #require(made)
            self.path = String(decoding: template.dropLast().map(UInt8.init(bitPattern:)), as: UTF8.self)
        }

        deinit { Self.remove(path) }

        private static func remove(_ path: String) {
            if unsafe unlink(path) == 0 { return }
            if let stream = unsafe opendir(path) {
                while let entry = unsafe readdir(stream) {
                    let name = withUnsafeBytes(of: unsafe entry.pointee.d_name) { bytes in
                        unsafe String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
                    }
                    if name != ".", name != ".." { remove("\(path)/\(name)") }
                }
                unsafe closedir(stream)
            }
            unsafe rmdir(path)
        }
    }

    extension Directory {
        func open(_ name: String, _ flags: Int32 = O_RDWR | O_CREAT) throws -> ISO.`9945`.Kernel.Descriptor {
            let descriptor = unsafe ISO_9945_C_Library.open("\(path)/\(name)", flags | O_CLOEXEC, 0o640)
            try #require(descriptor >= 0)
            return ISO.`9945`.Kernel.Descriptor(_rawValue: descriptor)
        }

        func write(_ text: String, to name: String) throws {
            let descriptor = try open(name, O_WRONLY | O_CREAT | O_TRUNC)
            let bytes = Array(text.utf8)
            let written = unsafe ISO_9945_C_Library.write(descriptor._rawValue, bytes, bytes.count)
            try #require(written == bytes.count)
        }

        func makeDirectory(_ name: String) throws {
            try #require(unsafe mkdir("\(path)/\(name)", 0o755) == 0)
        }

        func text(of name: String) throws -> String {
            let descriptor = try open(name, O_RDONLY)
            var bytes = [UInt8](repeating: 0, count: 256)
            let count = unsafe read(descriptor._rawValue, &bytes, bytes.count)
            try #require(count >= 0)
            return String(decoding: bytes[..<count], as: UTF8.self)
        }
    }
#endif
