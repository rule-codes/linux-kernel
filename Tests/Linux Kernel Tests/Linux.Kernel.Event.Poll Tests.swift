#if os(Linux)
    import ISO_9945_C_Library
    @_spi(Syscall) import ISO_9945
    @_spi(Syscall) @testable import Linux_Kernel
    import Testing

    @Suite struct `Linux.Kernel.Event.Poll Tests` {
        @Test func `the timeout is minus one without a duration and whole milliseconds with one`() {
            #expect(Linux.Kernel.Event.Poll.milliseconds(nil) == -1)
            #expect(Linux.Kernel.Event.Poll.milliseconds(.seconds(1)) == 1000)
        }

        @Test func `the timeout saturates at the limits of the duration`() {
            #expect(Linux.Kernel.Event.Poll.milliseconds(.seconds(Int64.max)) == Int32.max)
            #expect(Linux.Kernel.Event.Poll.milliseconds(.seconds(Int64.min)) == Int32.min)
            #expect(Linux.Kernel.Event.Poll.milliseconds(Swift.Duration(attoseconds: .max)) == Int32.max)
            #expect(Linux.Kernel.Event.Poll.milliseconds(Swift.Duration(attoseconds: .min)) == Int32.min)
        }
    }

    private typealias Poll = Linux.Kernel.Event.Poll

    private func ready(_ poll: borrowing Linux.Kernel.Event.Poll) throws -> [Linux.Kernel.Event.Poll.Event] {
        var events = [Poll.Event](repeating: .init(), count: 4)
        let count = Int(bitPattern: try poll.poll(events: &events, timeout: .zero))
        return Array(events[..<count])
    }

    extension `Linux.Kernel.Event.Poll Tests` {
        @Test func `a modified interest reports its new data`() throws {
            let poll = try Poll()
            let counter = try Linux.Kernel.Event.Descriptor.create(value: 1)
            try poll.add(fd: counter.descriptor, event: .init(events: .in, data: .init(_unchecked: 1)))
            #expect(try ready(poll) == [.init(events: .in, data: .init(_unchecked: 1))])

            try poll.modify(fd: counter.descriptor, event: .init(events: .out, data: .init(_unchecked: 2)))
            #expect(try ready(poll) == [.init(events: .out, data: .init(_unchecked: 2))])
        }

        @Test func `one wait reports no more than fit the stack and the next reports the rest`() throws {
            let poll = try Poll()

            func watch(_ index: Int) throws {
                guard index < 100 else { return try drain() }
                let counter = try Linux.Kernel.Event.Descriptor.create(value: 1)
                let data = Poll.Data(_unchecked: UInt64(index))
                try poll.add(fd: counter.descriptor, event: .init(events: [.in, .et], data: data))
                try watch(index + 1)
                _ = consume counter
            }

            func drain() throws {
                var events = [Poll.Event](repeating: .init(), count: 256)
                let first = Int(bitPattern: try poll.poll(events: &events, timeout: .zero))
                var reported = events[..<first].map(\.data)
                let second = Int(bitPattern: try poll.poll(events: &events, timeout: .zero))
                reported += events[..<second].map(\.data)

                #expect(first < 100)
                #expect(first + second == 100)
                #expect(Set(reported).count == 100)
            }

            try watch(0)
        }

        @Test func `a removed descriptor reports nothing and cannot be removed again`() throws {
            let poll = try Poll()
            let counter = try Linux.Kernel.Event.Descriptor.create(value: 1)
            try poll.add(fd: counter.descriptor, event: .init(events: .in))
            try poll.remove(fd: counter.descriptor)
            #expect(try ready(poll).isEmpty)
            #expect(throws: Poll.Error.ctl(.posix(ENOENT))) { try poll.remove(fd: counter.descriptor) }
        }

        @Test func `a wait without room for events reports none`() throws {
            let poll = try Poll()
            var events: [Poll.Event] = []
            #expect(try poll.poll(events: &events, timeout: nil) == .zero)
        }

        @Test func `the kernel's refusals name their operation`() throws {
            #expect(throws: Poll.Error.create(.posix(EINVAL))) { _ = try Poll(flags: .init(rawValue: -1)) }

            let poll = try Poll()
            let null = ISO.`9945`.Kernel.Descriptor(_rawValue: unsafe open("/dev/null", O_RDONLY))
            try #require(dup2(null._rawValue, poll.descriptor._rawValue) >= 0)
            var events = [Poll.Event(events: .in)]
            #expect(throws: Poll.Error.wait(.posix(EINVAL))) { try poll.poll(events: &events, timeout: .zero) }
        }

        @Test func `a wakeup makes the poll ready`() throws {
            let poll = try Poll()
            let counter = try Linux.Kernel.Event.Descriptor.create()
            let wake = try poll.wakeup(eventfd: counter)
            #expect(try ready(poll).isEmpty)
            wake()
            #expect(try ready(poll) == [.init(events: .in)])
        }
    }

    extension `Linux.Kernel.Event.Poll Tests` {
        @Test func `reading watches for input and for the peer's end`() {
            #expect(Poll.Events(interest: .read) == [.in, .rdhup])
            #expect(Poll.Events(interest: .write) == .out)
            #expect(Poll.Events(interest: [.read, .write, .priority]) == [.in, .rdhup, .out, .pri])
            #expect(Poll.Events(interest: []) == [])
        }

        @Test func `a pointer is carried as its address`() {
            var value = 7
            withUnsafeMutablePointer(to: &value) { pointer in
                let address = UInt64(UInt(bitPattern: pointer))
                #expect(unsafe Poll.Data(UnsafeRawPointer(pointer)).underlying == address)
                #expect(unsafe Poll.Data(pointer: UnsafePointer(pointer)).underlying == address)
                #expect(unsafe Poll.Data(pointer: pointer).underlying == address)
            }
        }

        @Test func `an event is told apart by its events and by its data`() {
            var event = Poll.Event(events: .in, data: .init(_unchecked: 1))
            let original = event
            event.data = .init(_unchecked: 2)
            #expect(event.data == .init(_unchecked: 2))
            #expect(event != original)
            event.data = original.data
            event.events = [.in, .out]
            #expect(event.events == [.in, .out])
            #expect(event != original)
            #expect(Set([original, event, original]).count == 2)
        }
    }
#endif
