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

        @Test func `a range copy of a negative length is refused and moves nothing`() throws {
            let directory = try Directory()
            try directory.write("abcdefgh", to: "source")
            let source = try directory.open("source")
            let target = try directory.open("target")
            var sourceOffset = ISO.`9945`.Kernel.File.Offset(0)
            var targetOffset = ISO.`9945`.Kernel.File.Offset(0)
            #expect(throws: ISO.`9945`.Kernel.Copy.Error.platform(code: .posix(EINVAL))) {
                try Copy.Range.copy(
                    from: source,
                    sourceOffset: &sourceOffset,
                    to: target,
                    destOffset: &targetOffset,
                    length: ISO.`9945`.Kernel.File.Size(-1)
                )
            }
            #expect(sourceOffset == 0)
            #expect(targetOffset == 0)
            #expect(try directory.text(of: "target").isEmpty)
        }

        @Test(arguments: [100, Int64.max])
        func `a whole copy stops at the source's end`(length: Int64) throws {
            let directory = try Directory()
            try directory.write("abcdefgh", to: "source")
            let source = try directory.open("source")
            let target = try directory.open("target")
            try File.Clone.CopyRange.copy(source: source, destination: target, length: ISO.`9945`.Kernel.File.Size(length))
            #expect(try directory.text(of: "target") == "abcdefgh")
        }

        @Test func `a whole copy goes on with what a step left, until it is all copied or a step copies nothing`() throws {
            func asked(_ steps: [Int64]) throws -> [ISO.`9945`.Kernel.File.Size] {
                var steps = steps
                var asked: [ISO.`9945`.Kernel.File.Size] = []
                try File.Clone.CopyRange.copy(length: 10) { length throws(File.Clone.Error.Syscall) in
                    asked.append(length)
                    return ISO.`9945`.Kernel.File.Size(steps.removeFirst())
                }
                return asked
            }
            #expect(try asked([3, 7]) == [10, 7])
            #expect(try asked([3, 0]) == [10, 7])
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

        @Test func `btrfs and xfs can share bytes between files, others cannot`() {
            #expect(File.Clone.Capability(.btrfs) == .reflink)
            #expect(File.Clone.Capability(.xfs) == .reflink)
            #expect(File.Clone.Capability(.ext4) == .none)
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

        @Test func `a rename that is refused says why`() throws {
            let directory = try Directory()
            try directory.write("one", to: "a")
            let a = "\(directory.path)/a"
            #expect(throws: ISO.`9945`.Kernel.File.Rename.Error.notSupported) {
                try unsafe File.Rename.renameat2(
                    oldDirFD: AT_FDCWD,
                    oldPath: a,
                    newDirFD: AT_FDCWD,
                    newPath: "\(directory.path)/b",
                    flags: [.noreplace, .exchange]
                )
            }
            #expect(throws: ISO.`9945`.Kernel.File.Rename.Error.platform(.posix(ENOENT))) {
                try unsafe File.Rename.exchange(a, "\(directory.path)/b")
            }
            let refused = #expect(throws: ISO.`9945`.Kernel.File.Rename.Error.self) {
                try unsafe File.Rename.renameat2(
                    oldDirFD: AT_FDCWD,
                    oldPath: "/sys/kernel/uevent_seqnum",
                    newDirFD: AT_FDCWD,
                    newPath: "/sys/kernel/none",
                    flags: []
                )
            }
            guard case .permission = refused else {
                Issue.record("the files of sysfs are nobody's to rename: \(String(describing: refused))")
                return
            }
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
            #expect(try Extended.list(path: link.view).contains("user.rule"))
            #expect(try !Extended.list(path: link.view, resolution: .link).contains("user.rule"))
            #expect(try Extended.get(name: "user.rule", path: link.view) == value)
            #expect(Self.code { try Extended.get(name: "user.rule", path: link.view, resolution: .link) } == .posix(ENODATA))
            #expect(Self.code { try Extended.remove(name: "user.rule", path: link.view, resolution: .link) } == .posix(EPERM))
            let file = try directory.open("file")
            #expect(try Extended.get(name: "user.rule", file) == value)
            try Extended.remove(name: "user.rule", path: link.view)
            #expect(try !Extended.list(file).contains("user.rule"))
        }

        @Test func `a name without a namespace is refused at a descriptor`() throws {
            let directory = try Directory()
            let file = try directory.open("file")
            let value: [UInt8] = [1]
            let refused = value.withUnsafeBytes { bytes in
                Self.code { try unsafe Extended.set(name: "rule", value: bytes, file) }
            }
            #expect(refused == .posix(EOPNOTSUPP))
        }

        @Test func `an attribute that grows or shrinks between its size and its read is read whole`() throws {
            var values: [[UInt8]] = [[1], [1, 2, 3], [1, 2, 3], [4, 5]]
            let value = try unsafe Extended.probed { (buffer: UnsafeMutablePointer<UInt8>?, size) in
                let value = values.removeFirst()
                if size == 0 { return value.count }
                guard value.count <= size else {
                    errno = ERANGE
                    return -1
                }
                unsafe buffer?.initialize(from: value, count: value.count)
                return value.count
            }
            #expect(value == [4, 5])
            #expect(values.isEmpty)
        }

        @Test func `an attribute that is gone between its size and its read is not found`() {
            let code = Self.code {
                try unsafe Extended.probed { (_: UnsafeMutablePointer<UInt8>?, size) in
                    if size == 0 { return 1 }
                    errno = ENODATA
                    return -1
                }
            }
            #expect(code == .posix(ENODATA))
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

        @Test func `an open request keeps every option bit, the highest included`() {
            let options = ISO.`9945`.Kernel.File.Open.Options(rawValue: .min | O_CREAT)
            var how = File.Open.How(access: .writeOnly, options: options)
            #expect(how.access == .writeOnly)
            #expect(how.options == options)
            how.options = .init(rawValue: .min)
            #expect(how.access == .writeOnly)
            #expect(how.options == .init(rawValue: .min))
        }
    }
#endif
