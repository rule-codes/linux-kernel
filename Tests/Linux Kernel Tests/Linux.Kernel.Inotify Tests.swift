#if os(Linux)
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
    }
#endif
