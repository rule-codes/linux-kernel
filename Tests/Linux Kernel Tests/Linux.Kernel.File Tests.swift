#if os(Linux)
    import Error
    import ISO_9945_C_Library
    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_File
    @_spi(Syscall) @testable import Linux_Kernel
    import Path
    import Testing

    @Suite struct `Linux.Kernel.File Tests` {}

    private typealias File = Linux.Kernel.File
    private typealias Copy = Linux.Kernel.Copy

    extension `Linux.Kernel.File Tests` {
        @Test func `a range copy moves both offsets past what it copied`() throws {
            let directory = try Directory()
            try directory.write("abcdefgh", to: "source")
            let source = try directory.open("source")
            let target = try directory.open("target")
            var sourceOffset = ISO.`9945`.Kernel.File.Offset(2)
            var targetOffset = ISO.`9945`.Kernel.File.Offset(0)
            let copied = try Copy.Range.copy(
                from: source,
                sourceOffset: &sourceOffset,
                to: target,
                destOffset: &targetOffset,
                length: 4
            )
            #expect(copied == 4)
            #expect(sourceOffset == 6)
            #expect(targetOffset == 4)
            #expect(try directory.text(of: "target") == "cdef")
        }

        @Test func `a whole copy stops at the source's end`() throws {
            let directory = try Directory()
            try directory.write("abcdefgh", to: "source")
            let source = try directory.open("source")
            let target = try directory.open("target")
            try File.Clone.CopyRange.copy(source: source, destination: target, length: 100)
            #expect(try directory.text(of: "target") == "abcdefgh")
        }

        @Test func `a clone shares the source's bytes where the file system can, and says so where it cannot`() throws {
            let directory = try Directory()
            try directory.write("abcdefgh", to: "source")
            let source = try directory.open("source")
            let target = try directory.open("target")
            let isCloned = try File.Clone.Ficlone.attempt(source: source, destination: target)
            #expect(try directory.text(of: "target") == (isCloned ? "abcdefgh" : ""))
            do throws(ISO.`9945`.Kernel.Copy.Error) {
                try Copy.Clone.perform(from: source, to: target)
                #expect(isCloned)
            } catch {
                #expect(!isCloned)
                #expect(error == .unsupported)
            }
        }

        @Test func `copying from no descriptor is refused`() throws {
            let directory = try Directory()
            let target = try directory.open("target")
            let none = ISO.`9945`.Kernel.Descriptor.invalid
            #expect(throws: ISO.`9945`.Kernel.Copy.Error.invalidDescriptor) { try Copy.Clone.perform(from: none, to: target) }
            #expect(throws: File.Clone.Error.Syscall.self) {
                try File.Clone.Ficlone.attempt(source: none, destination: target)
            }
            #expect(throws: File.Clone.Error.Syscall.self) {
                try File.Clone.CopyRange.copy(source: none, destination: target, length: 1)
            }
        }

        @Test func `the size and the clone capability are read at a path`() throws {
            let directory = try Directory()
            try directory.write("abcdefgh", to: "source")
            let path = try Path(validating: "\(directory.path)/source")
            #expect(try File.Clone.Metadata.size(at: path.view) == 8)
            let processes = try Path(validating: "/proc")
            #expect(try File.Clone.Capability.probe(at: processes.view) == .none)

            let missing = try Path(validating: "\(directory.path)/missing")
            #expect(throws: File.Clone.Error.Syscall.self) { try File.Clone.Metadata.size(at: missing.view) }
            #expect(throws: File.Clone.Error.Syscall.self) { try File.Clone.Capability.probe(at: missing.view) }
        }

        @Test(arguments: ["/", "/proc"])
        func `the stats of a file system give its magic number and what statvfs gives`(name: String) throws {
            let path = try Path(validating: name)
            let stats = try File.System.stats(path: path.view)
            let standard = try ISO.`9945`.Kernel.File.System.Stats.get(path: path.view)
            #expect(stats.type != nil)
            #expect((stats.type == .proc) == (name == "/proc"))
            #expect(stats.options == standard.options)
            #expect(stats.fsid == standard.fsid)
            #expect(stats.blockSize == standard.blockSize)
            #expect(stats.blocks == standard.blocks)
            #expect(stats.files == standard.files)
            #expect(stats.nameMax == standard.nameMax)
        }

        @Test func `the stats of a descriptor are those of its file system`() throws {
            let raw = unsafe ISO_9945_C_Library.open("/proc/self/stat", O_RDONLY | O_CLOEXEC)
            try #require(raw >= 0)
            let stats = try File.System.stats(ISO.`9945`.Kernel.Descriptor(_rawValue: raw))
            let processes: Path = "/proc"
            #expect(stats == (try File.System.stats(path: processes.view)))
            #expect(throws: ISO.`9945`.Kernel.File.System.Stats.Error.handle(.invalid)) {
                try File.System.stats(ISO.`9945`.Kernel.Descriptor.invalid)
            }
            let missing: Path = "/nowhere/file"
            #expect(throws: ISO.`9945`.Kernel.File.System.Stats.Error.path(.notFound)) {
                try File.System.stats(path: missing.view)
            }
        }

        @Test func `a data flush needs a descriptor`() throws {
            let directory = try Directory()
            let file = try directory.open("file")
            try ISO.`9945`.Kernel.File.Flush.data(file)
            #expect(throws: ISO.`9945`.Kernel.File.Flush.Error.self) { try ISO.`9945`.Kernel.File.Flush.data(.invalid) }
        }
    }

    extension `Linux.Kernel.File Tests` {
        @Test func `a rename without clobbering keeps the file that is there`() throws {
            let directory = try Directory()
            try directory.write("one", to: "a")
            try directory.write("two", to: "b")
            let a = try Path(validating: "\(directory.path)/a")
            let b = try Path(validating: "\(directory.path)/b")
            let c = try Path(validating: "\(directory.path)/c")
            #expect(throws: ISO.`9945`.Kernel.File.Rename.Error.exists) {
                try File.Rename.noClobber(from: a.view, to: b.view)
            }
            try File.Rename.noClobber(from: a.view, to: c.view)
            #expect(try directory.text(of: "b") == "two")
            #expect(try directory.text(of: "c") == "one")
            #expect(unsafe access("\(directory.path)/a", F_OK) != 0)
        }

        @Test func `an exchange swaps two files`() throws {
            let directory = try Directory()
            try directory.write("one", to: "a")
            try directory.write("two", to: "b")
            try unsafe File.Rename.exchange("\(directory.path)/a", "\(directory.path)/b")
            #expect(try directory.text(of: "a") == "two")
            #expect(try directory.text(of: "b") == "one")
        }
    }

    extension `Linux.Kernel.File Tests` {
        typealias Extended = Linux.Kernel.File.Attributes.Extended

        static func code<T>(_ body: () throws -> T) -> Error::Error.Code? {
            let error = #expect(throws: Extended.Error.self) { try body() }
            return error?.code
        }

        @Test(arguments: [Linux.Kernel.File.Attributes.Extended.Resolution.follow, .link])
        func `an attribute is set, listed, read and removed at a path`(
            resolution: Linux.Kernel.File.Attributes.Extended.Resolution
        ) throws {
            let directory = try Directory()
            try directory.write("", to: "file")
            let path = try Path(validating: "\(directory.path)/file")
            let value: [UInt8] = [1, 0, 255]
            #expect(!(try Extended.list(path: path.view, resolution: resolution)).contains("user.rule"))
            try value.withUnsafeBytes { bytes in
                try unsafe Extended.set(name: "user.rule", value: bytes, path: path.view, resolution: resolution)
            }
            #expect(try Extended.list(path: path.view, resolution: resolution).contains("user.rule"))
            #expect(try Extended.get(name: "user.rule", path: path.view, resolution: resolution) == value)
            try Extended.remove(name: "user.rule", path: path.view, resolution: resolution)
            #expect(Self.code { try Extended.get(name: "user.rule", path: path.view, resolution: resolution) } == .posix(ENODATA))
            #expect(Self.code { try Extended.remove(name: "user.rule", path: path.view, resolution: resolution) } == .posix(ENODATA))
        }

        @Test func `an attribute is set, listed, read and removed at a descriptor`() throws {
            let directory = try Directory()
            let file = try directory.open("file")
            let value: [UInt8] = [4, 5]
            try value.withUnsafeBytes { bytes in try unsafe Extended.set(name: "user.rule", value: bytes, file) }
            #expect(try Extended.list(file).contains("user.rule"))
            #expect(try Extended.get(name: "user.rule", file) == value)
            try Extended.remove(name: "user.rule", file)
            #expect(Self.code { try Extended.remove(name: "user.rule", file) } == .posix(ENODATA))
            #expect(!(try Extended.list(file)).contains("user.rule"))
        }

        @Test func `only a link's own resolution refuses the user attributes of a link`() throws {
            let directory = try Directory()
            try directory.write("", to: "file")
            try #require(unsafe symlink("file", "\(directory.path)/link") == 0)
            let link = try Path(validating: "\(directory.path)/link")
            let value: [UInt8] = [1]
            try value.withUnsafeBytes { bytes in
                try unsafe Extended.set(name: "user.rule", value: bytes, path: link.view)
                let refused = Self.code {
                    try unsafe Extended.set(name: "user.rule", value: bytes, path: link.view, resolution: .link)
                }
                #expect(refused == .posix(EPERM))
            }
            let file = try directory.open("file")
            #expect(try Extended.get(name: "user.rule", file) == value)
        }

        @Test func `an empty value is read as no bytes`() throws {
            let directory = try Directory()
            let file = try directory.open("file")
            try unsafe Extended.set(name: "user.rule", value: UnsafeRawBufferPointer(start: nil, count: 0), file)
            #expect(try Extended.get(name: "user.rule", file).isEmpty)
        }
    }

    extension `Linux.Kernel.File Tests` {
        @Test(arguments: [
            ISO.`9945`.Kernel.File.Open.Access.readOnly, .writeOnly, .readWrite,
        ])
        func `an open request keeps its access beside its options`(access: ISO.`9945`.Kernel.File.Open.Access) {
            let options = ISO.`9945`.Kernel.File.Open.Options(rawValue: O_CREAT | O_EXCL)
            var how = File.Open.How(access: access, mode: .init(rawValue: 0o600), resolve: .beneath, options: options)
            #expect(how.access == access)
            #expect(how.options == options)
            #expect(how.mode == .init(rawValue: 0o600))
            #expect(how.resolve == .beneath)

            how.options = .init(rawValue: O_TRUNC)
            #expect(how.access == access)
            #expect(how.options == .init(rawValue: O_TRUNC))
            how.access = .readWrite
            how.mode = .init(rawValue: 0o640)
            how.resolve = [.noSymlinks, .inRoot]
            #expect(how.access == .readWrite)
            #expect(how.options == .init(rawValue: O_TRUNC))
            #expect(how.mode == .init(rawValue: 0o640))
            #expect(how.resolve == [.noSymlinks, .inRoot])
        }
    }
#endif
