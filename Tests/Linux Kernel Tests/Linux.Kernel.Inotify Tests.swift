#if os(Linux)
    import Error
    import ISO_9945_C_Library
    import ISO_9945
    import Linux_Kernel
    import Path
    import Testing

    @Suite struct `Linux.Kernel.Inotify Tests` {}

    private typealias Inotify = Linux.Kernel.Inotify

    private func record(_ watch: Int32, _ mask: Inotify.Mask, _ cookie: UInt32, _ name: [UInt8]) -> [UInt8] {
        var bytes: [UInt8] = []
        for value in [UInt32(bitPattern: watch), UInt32(mask), cookie, UInt32(name.count)] {
            withUnsafeBytes(of: value) { unsafe bytes.append(contentsOf: $0) }
        }
        return bytes + name
    }

    extension `Linux.Kernel.Inotify Tests` {

        @Test func `a buffer with several events decodes each in order`() throws {
            let bytes =
                record(1, .create, 0, Array("a".utf8) + [0, 0, 0])
                + record(2, .movedFrom, 7, Array("bc".utf8) + [0, 0])
            let events = try Inotify.Event.decode(bytes.span)
            #expect(events.map(\.watch) == [Inotify.Watch(rawValue: 1), Inotify.Watch(rawValue: 2)])
            #expect(events.map(\.mask) == [.create, .movedFrom])
            #expect(events.map(\.cookie.rawValue) == [0, 7])
            #expect(events.map(\.name) == [Array("a".utf8), Array("bc".utf8)])
        }

        @Test func `an empty name and a padded name decode without the padding`() throws {
            let bytes =
                record(3, .modify, 0, [])
                + record(3, .modify, 0, Array("file".utf8) + [UInt8](repeating: 0, count: 12))
            let events = try Inotify.Event.decode(bytes.span)
            #expect(events.map(\.name) == [[], Array("file".utf8)])
        }

        @Test func `an overflow event names no watch`() throws {
            let events = try Inotify.Event.decode(record(-1, .overflow, 0, []).span)
            #expect(events == [Inotify.Event(watch: nil, mask: .overflow, cookie: .init(rawValue: 0), name: [])])
        }

        @Test func `a buffer that ends inside an event is refused`() {
            let bytes = Array(record(1, .create, 0, [1, 2, 3, 4]).dropLast(2))
            #expect(throws: Inotify.Error.truncated) { try Inotify.Event.decode(bytes.span) }
        }

        @Test func `a watch reports what is made in a directory until it is removed`() throws {
            let directory = try Directory()
            let path = try Path(validating: directory.path)
            let inotify = try Inotify.create()
            let watch = try Inotify.add(watch: path.view, mask: .create, to: inotify)
            #expect(throws: Inotify.Error.wouldBlock) { try Inotify.read(from: inotify) }

            try directory.write("x", to: "child")
            let events = try Inotify.read(from: inotify)
            #expect(events == [Inotify.Event(watch: watch, mask: .create, cookie: .init(rawValue: 0), name: Array("child".utf8))])

            try Inotify.remove(watch, from: inotify)
            #expect(try Inotify.read(from: inotify).map(\.mask) == [.ignored])
        }

        @Test func `a buffer that ends inside a header is refused`() {
            let bytes = record(1, .create, 0, []).dropLast()
            #expect(throws: Inotify.Error.truncated) { try Inotify.Event.decode(Array(bytes).span) }
        }

        @Test func `a name longer than any buffer is refused`() {
            let bytes = [UInt8](repeating: 0xFF, count: 16)
            #expect(throws: Inotify.Error.truncated) { try Inotify.Event.decode(bytes.span) }
        }

        @Test func `no bytes hold no event`() throws {
            #expect(try Inotify.Event.decode([UInt8]().span).isEmpty)
        }

        @Test func `the kernel's refusals are thrown`() throws {
            let directory = try Directory()
            let missing = try Path(validating: directory.path + "/missing")
            let inotify = try Inotify.create()
            #expect(throws: Inotify.Error.create(.posix(EINVAL))) { _ = try Inotify.create(options: .init(rawValue: 1)) }
            #expect(throws: Inotify.Error.add(.posix(ENOENT))) {
                try Inotify.add(watch: missing.view, mask: .create, to: inotify)
            }
            #expect(throws: Inotify.Error.remove(.posix(EINVAL))) {
                try Inotify.remove(Inotify.Watch(rawValue: 1), from: inotify)
            }
            let folder = try directory.open(".", O_RDONLY)
            #expect(throws: Inotify.Error.read(.posix(EISDIR))) { try Inotify.read(from: folder) }
        }

        @Test func `each error says what failed`() {
            let code = Error::Error.Code.posix(EINVAL)
            #expect(Inotify.Error.create(code).description.hasPrefix("inotify_init1 failed"))
            #expect(Inotify.Error.add(code).description.hasPrefix("inotify_add_watch failed"))
            #expect(Inotify.Error.remove(code).description.hasPrefix("inotify_rm_watch failed"))
            #expect(Inotify.Error.read(code).description.hasPrefix("inotify read failed"))
            #expect(Inotify.Error.limit.description == "the user's limit on inotify watches is reached")
            #expect(Inotify.Error.truncated.description == "inotify buffer ends inside an event")
            #expect(Inotify.Error.wouldBlock.description == "operation would block")
        }

        @Test func `the options and masks have the kernel's bits`() {
            #expect(Int32(Inotify.Options.cloexec) == 0o2000000)
            #expect(Int32(Inotify.Options.nonblock) == 0o4000)
            let masks: [Inotify.Mask] = [
                .access, .modify, .attributes, .closeWrite, .closeNoWrite, .open, .movedFrom, .movedTo, .create,
                .delete, .deleteSelf, .moveSelf, .unmount, .overflow, .ignored, .onlyDirectory, .noFollow,
                .excludeUnlinked, .createOnly, .append, .isDirectory, .once,
            ]
            let bits: [UInt32] = [
                0x1, 0x2, 0x4, 0x8, 0x10, 0x20, 0x40, 0x80, 0x100,
                0x200, 0x400, 0x800, 0x2000, 0x4000, 0x8000, 0x100_0000, 0x200_0000,
                0x400_0000, 0x1000_0000, 0x2000_0000, 0x4000_0000, 0x8000_0000,
            ]
            #expect(masks.map { UInt32($0) } == bits)
        }
    }
#endif
