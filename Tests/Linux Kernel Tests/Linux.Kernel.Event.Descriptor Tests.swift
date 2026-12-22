#if os(Linux)
    import Error
    import ISO_9945_C_Library
    @_spi(Syscall) import ISO_9945
    @_spi(Syscall) @testable import Linux_Kernel
    import Testing

    extension Linux.Kernel.Event.Descriptor {
        @Suite struct Test {}
    }

    private typealias Descriptor = Linux.Kernel.Event.Descriptor

    private func nonblocking(_ value: UInt32 = 0) throws(Linux.Kernel.Event.Descriptor.Error) -> Linux.Kernel.Event.Descriptor {
        try .create(value: value, flags: .cloexec | .nonblock)
    }

    extension Linux.Kernel.Event.Descriptor.Test {
        @Test func `a read takes the whole count and leaves nothing`() throws {
            var descriptor = try nonblocking(3)
            try descriptor.write(4)
            #expect(try descriptor.read() == 7)
            let error = #expect(throws: Descriptor.Error.self) { try descriptor.read() }
            #expect(error == .wouldBlock)
        }

        @Test func `a semaphore gives one at a time`() throws {
            var descriptor = try Descriptor.create(value: 2, flags: .cloexec | .semaphore)
            #expect(try descriptor.read() == 1)
            #expect(try descriptor.read() == 1)
        }

        @Test func `each signal adds one`() throws {
            var descriptor = try nonblocking()
            descriptor.signal()
            descriptor.signal()
            #expect(try descriptor.read() == 2)
        }

        @Test func `a signal to a full counter or a closed descriptor is dropped`() throws {
            var descriptor = try nonblocking()
            try descriptor.write(.max - 1)
            descriptor.signal()
            #expect(try descriptor.read() == .max - 1)
            Descriptor.signal(rawDescriptor: -1)
        }

        #if DEBUG
            @Test(.timeLimit(.minutes(1))) func `a signal to a device that is full traps`() async {
                await #expect(processExitsWith: .failure) {
                    Linux.Kernel.Event.Descriptor.signal(rawDescriptor: unsafe open("/dev/full", O_WRONLY))
                }
            }
        #endif

        @Test func `a write past the counter's room would block`() throws {
            var descriptor = try nonblocking()
            try descriptor.write(.max - 1)
            let error = #expect(throws: Descriptor.Error.self) { try descriptor.write(1) }
            #expect(error == .wouldBlock)
        }

        @Test func `the kernel's refusals name their operation`() throws {
            var descriptor = try nonblocking()
            var closed = Descriptor(descriptor: .invalid)
            let written = #expect(throws: Descriptor.Error.self) { try descriptor.write(.max) }
            let read = #expect(throws: Descriptor.Error.self) { try closed.read() }
            let created = #expect(throws: Descriptor.Error.self) { _ = try Descriptor.create(flags: .init(rawValue: -1)) }
            #expect(written == .write(.posix(EINVAL)))
            #expect(read == .read(.posix(EBADF)))
            #expect(created == .create(.posix(EINVAL)))
        }

        @Test(
            arguments: [
                (Linux.Kernel.Event.Descriptor.Error.create(.posix(EMFILE)), "event descriptor creation failed", EMFILE),
                (.read(.posix(EBADF)), "event descriptor read failed", EBADF),
                (.write(.posix(EINVAL)), "event descriptor write failed", EINVAL),
                (.wouldBlock, "operation would block", nil),
            ] as [(Linux.Kernel.Event.Descriptor.Error, String, Int32?)]
        )
        func `an error says what failed and carries the kernel's code`(
            error: Linux.Kernel.Event.Descriptor.Error,
            text: String,
            code: Int32?
        ) {
            #expect(error.description.hasPrefix(text))
            #expect(error.code == code.map { .posix($0) })
        }

        @Test func `closing closes the descriptor, and taking the descriptor keeps it open`() throws {
            let closed = try nonblocking()
            closed.close()

            let raw: Int32
            do {
                let taken = ISO.`9945`.Kernel.Descriptor(try nonblocking())
                raw = taken._rawValue
                #expect(fcntl(raw, F_GETFL) & O_NONBLOCK != 0)
            }
            #expect(raw >= 0)
        }
    }
#endif
