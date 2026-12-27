#if os(Linux)
    import Error
    import ISO_9945_C_Library
    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_Process
    import ISO_9945_Kernel_Signal
    @_spi(Syscall) @testable import Linux_Kernel
    import Pair
    import Random
    import Testing

    @Suite struct `Linux.Kernel.Descriptor Tests` {}

    private typealias Kernel = Linux.Kernel

    extension `Linux.Kernel.Descriptor Tests` {
        @Test func `a duplicate takes the place of its destination and closes on exec`() throws {
            let source = try Kernel.Event.Descriptor.create(value: 5, flags: .nonblock)
            var target = try Kernel.Event.Descriptor.create()
            try Kernel.Descriptor.Duplicate.duplicate(
                source: source.descriptor,
                destination: target.descriptor,
                flags: .closeOnExec
            )
            #expect(try target.read() == 5)
            #expect(fcntl(target.descriptor._rawValue, F_GETFD) == FD_CLOEXEC)
        }

        @Test func `a duplicate of no descriptor, or onto itself, is refused`() throws {
            let source = try Kernel.Event.Descriptor.create()
            #expect(throws: ISO.`9945`.Kernel.Descriptor.Duplicate.Error.handle(.invalid)) {
                try Kernel.Descriptor.Duplicate.duplicate(source: .invalid, destination: source.descriptor, flags: [])
            }
            #expect(throws: ISO.`9945`.Kernel.Descriptor.Duplicate.Error.platform(.init(code: .posix(EINVAL)))) {
                try Kernel.Descriptor.Duplicate.duplicate(source: source.descriptor, destination: source.descriptor, flags: [])
            }
        }

        @Test func `a pipe's end reads what its other end wrote, with the asked flags`() throws {
            let pipe: Pair<ISO.`9945`.Kernel.Descriptor, ISO.`9945`.Kernel.Descriptor> =
                try Kernel.Pipe.pipe2(flags: [.closeOnExec, .nonBlock])
            let bytes: [UInt8] = [1, 2, 3]
            #expect(unsafe write(pipe.second._rawValue, bytes, 3) == 3)
            var received = [UInt8](repeating: 0, count: 8)
            #expect(unsafe read(pipe.first._rawValue, &received, 8) == 3)
            #expect(received[..<3] == bytes[...])
            #expect(unsafe read(pipe.first._rawValue, &received, 8) == -1)
            #expect(fcntl(pipe.first._rawValue, F_GETFD) == FD_CLOEXEC)
        }

        @Test func `a pipe with unknown flags is refused`() {
            #expect(throws: ISO.`9945`.Kernel.Pipe.Error.platform(.init(code: .posix(EINVAL)))) {
                _ = try Kernel.Pipe.pipe2(flags: .init(rawValue: O_APPEND)) as (read: Int32, write: Int32)
            }
        }
    }

    extension `Linux.Kernel.Descriptor Tests` {
        @Test func `a process descriptor names a live process and is not ready while it runs`() throws {
            let process = try Kernel.Process.Descriptor.create(pid: .current)
            let poll = try Kernel.Event.Poll()
            try poll.add(fd: process.descriptor, event: .init(events: .in))
            var events = [Kernel.Event.Poll.Event](repeating: .init(), count: 1)
            #expect(try poll.poll(events: &events, timeout: .zero) == 0)
            process.close()
        }

        @Test func `a process that is not there has no descriptor`() {
            let error = #expect(throws: Kernel.Process.Descriptor.Error.self) {
                _ = try Kernel.Process.Descriptor.create(pid: .init(Int32.max))
            }
            #expect(error?.code == .posix(ESRCH))
            #expect(error?.description == "process descriptor creation failed (\(Error::Error.Code.posix(ESRCH)))")
        }

        @Test func `a signal descriptor is made for a set and refuses unknown flags`() throws {
            let signals = try ISO.`9945`.Kernel.Signal.Set(.user1)
            let descriptor = try Kernel.Signal.Descriptor.create(mask: signals)
            #expect(fcntl(descriptor.descriptor._rawValue, F_GETFD) == FD_CLOEXEC)
            descriptor.close()

            let error = #expect(throws: Kernel.Signal.Descriptor.Error.self) {
                _ = try Kernel.Signal.Descriptor.create(mask: signals, flags: -1)
            }
            #expect(error?.code == .posix(EINVAL))
            #expect(error?.description == "signal descriptor creation failed (\(Error::Error.Code.posix(EINVAL)))")
        }

        @Test func `a timer's errors say whether it was made or armed`() throws {
            let timer = try Kernel.Timer.Descriptor.create()
            let armed = #expect(throws: Kernel.Timer.Descriptor.Error.self) {
                try timer.arm(at: Kernel.Time.Specification(seconds: -1, nanoseconds: 0))
            }
            #expect(armed?.code == .posix(EINVAL))
            #expect(armed?.description == "timer descriptor arm failed (\(Error::Error.Code.posix(EINVAL)))")
            timer.close()

            let created = #expect(throws: Kernel.Timer.Descriptor.Error.self) {
                _ = try Kernel.Timer.Descriptor.create(flags: -1)
            }
            #expect(created?.code == .posix(EINVAL))
            #expect(created?.description == "timer descriptor creation failed (\(Error::Error.Code.posix(EINVAL)))")
        }

        @Test func `each kind of descriptor gives up its handle open`() throws {
            let process = ISO.`9945`.Kernel.Descriptor(try Kernel.Process.Descriptor.create(pid: .current))
            let signal = ISO.`9945`.Kernel.Descriptor(try Kernel.Signal.Descriptor.create(mask: .init()))
            let timer = ISO.`9945`.Kernel.Descriptor(try Kernel.Timer.Descriptor.create())
            #expect(fcntl(process._rawValue, F_GETFD) == FD_CLOEXEC)
            #expect(fcntl(signal._rawValue, F_GETFD) == FD_CLOEXEC)
            #expect(fcntl(timer._rawValue, F_GETFD) == FD_CLOEXEC)
        }
    }

    extension `Linux.Kernel.Descriptor Tests` {
        @Test func `the current thread is the one the kernel names`() {
            let thread = Kernel.Thread.ID.current
            var link = [CChar](repeating: 0, count: 64)
            let count = unsafe readlink("/proc/thread-self", &link, 64)
            let name = String(decoding: link.prefix(count).map(UInt8.init(bitPattern:)), as: UTF8.self)
            #expect(name.split(separator: "/").last == "\(thread.rawValue)")
            #expect(thread.description == "tid(\(thread.rawValue))")
        }

        @Test func `equal names are one element of a set`() throws {
            let names = Set([try Kernel.Thread.Name("one"), try Kernel.Thread.Name("two"), try Kernel.Thread.Name("one")])
            #expect(names.count == 2)
        }

        @Test func `random bytes fill the whole span`() throws {
            var bytes = [UInt8](repeating: 0, count: 64)
            var span = bytes.mutableSpan
            #expect(try Kernel.Random.getrandom(&span) == 64)
            #expect(bytes.contains { $0 != 0 })
        }

        @Test func `no bytes are filled in an empty buffer, and no address outside the process`() throws {
            #expect(try unsafe Kernel.Random.getrandom(UnsafeMutableRawBufferPointer(start: nil, count: 0)) == 0)
            #expect(throws: Kernel.Random.Error.systemError(EFAULT)) {
                try unsafe Kernel.Random.getrandom(
                    UnsafeMutableRawBufferPointer(start: UnsafeMutableRawPointer(bitPattern: 1), count: 16)
                )
            }
        }

        @Test func `an interruption and a pool that is not ready are named`() {
            #expect(Kernel.Random.Error(EINTR) == .interrupted)
            #expect(Kernel.Random.Error(EAGAIN) == .entropyNotReady)
            #expect(Kernel.Random.Error(ENOSYS) == .systemError(ENOSYS))
        }

        @Test(arguments: [(Kernel.Timer.Clock.monotonic, "1"), (.boottime, "7"), (.realtime, "0")])
        fileprivate func `a timer runs on the clock it was made for`(clock: Kernel.Timer.Clock, number: String) throws {
            let timer = try Kernel.Timer.Descriptor.create(clock: clock)
            let information = unsafe open("/proc/self/fdinfo/\(timer.descriptor._rawValue)", O_RDONLY | O_CLOEXEC)
            try #require(information >= 0)
            defer { close(information) }
            var bytes = [UInt8](repeating: 0, count: 1024)
            let count = unsafe read(information, &bytes, bytes.count)
            try #require(count > 0)
            let lines = String(decoding: bytes[..<count], as: UTF8.self).split(separator: "\n")
            #expect(lines.contains { $0 == "clockid: \(number)" })
        }
    }
#endif
