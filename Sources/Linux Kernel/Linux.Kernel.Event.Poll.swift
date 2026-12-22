#if os(Linux)

    public import Cardinal
    public import ISO_9945_Kernel_Time
    @_spi(Syscall) public import ISO_9945
    import Error

    internal import ISO_9945_C_Library

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.Event {

        @safe
        // swift-linter:disable:next unfrozen public type
        // REASON: its stored descriptor is `@_spi(Syscall)`, which a frozen struct cannot declare.
        public struct Poll: ~Copyable, Sendable {

            @_spi(Syscall)
            public let descriptor: ISO.`9945`.Kernel.Descriptor

            public init(flags: Create.Options = .cloexec) throws(Error) {
                self.descriptor = try Self.create(flags: flags)
            }
        }
    }

    extension Linux.Kernel.Event.Poll {

        public func add(
            fd: borrowing ISO.`9945`.Kernel.Descriptor,
            event: Event
        ) throws(Error) {
            try Self.ctl(self, op: .add, fd: fd, event: event)
        }

        public func modify(
            fd: borrowing ISO.`9945`.Kernel.Descriptor,
            event: Event
        ) throws(Error) {
            try Self.ctl(self, op: .modify, fd: fd, event: event)
        }

        public func remove(
            fd: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Error) {
            try Self.ctl(self, op: .delete, fd: fd)
        }

        public func poll(
            events: inout [Event],
            timeout: Swift.Duration?
        ) throws(Error) -> Cardinal {
            Cardinal(UInt(try Self.wait(self, events: &events, timeout: timeout)))
        }

        public func wakeup(
            eventfd: borrowing Linux.Kernel.Event.Descriptor
        ) throws(Error) -> @Sendable () -> Void {
            let wakeupEvent = Linux.Kernel.Event.Poll.Event(events: [.in, .et])
            try self.add(fd: eventfd.descriptor, event: wakeupEvent)
            let rawEfd = eventfd.descriptor._rawValue
            return {
                Linux.Kernel.Event.Descriptor.signal(rawDescriptor: rawEfd)
            }
        }
    }

    extension Linux.Kernel.Event.Poll {

        package static func create(
            flags: Create.Options = .cloexec
        ) throws(Linux.Kernel.Event.Poll.Error) -> ISO.`9945`.Kernel.Descriptor {
            let epfd = epoll_create1(.init(flags))
            guard epfd >= 0 else {
                throw .create(.posix(errno))
            }
            return ISO.`9945`.Kernel.Descriptor(_rawValue: epfd)
        }

        package static func ctl(
            _ epoll: borrowing Linux.Kernel.Event.Poll,
            op: Operation,
            fd: borrowing ISO.`9945`.Kernel.Descriptor,
            event: Event? = nil
        ) throws(Linux.Kernel.Event.Poll.Error) {
            let result: Int32
            result =
                if var cEvent = unsafe event?.cValue {
                    unsafe epoll_ctl(epoll.descriptor._rawValue, op.rawValue, fd._rawValue, &cEvent)
                } else {
                    epoll_ctl(epoll.descriptor._rawValue, op.rawValue, fd._rawValue, nil)
                }
            guard result == 0 else {
                throw .ctl(.posix(errno))
            }
        }

        internal static func wait(
            _ epoll: borrowing Linux.Kernel.Event.Poll,
            events: inout [Event],
            timeout: Int32
        ) throws(Linux.Kernel.Event.Poll.Error) -> Int {
            guard !events.isEmpty else { return 0 }

            let count = events.count
            let outcome: Result<Int, Linux.Kernel.Event.Poll.Error> = withUnsafeTemporaryAllocation(
                of: epoll_event.self,
                capacity: count
            ) { buffer in
                guard let baseAddress = buffer.baseAddress else {
                    preconditionFailure("A temporary allocation with non-zero capacity has a base address")
                }
                let result = unsafe epoll_wait(
                    epoll.descriptor._rawValue,
                    baseAddress,
                    Int32(count),
                    timeout
                )
                guard result >= 0 else {
                    let code = Error::Error.Code.posix(errno)
                    if code.posix == EINTR {
                        return .failure(.interrupted)
                    }
                    return .failure(.wait(code))
                }

                for index in events.indices.prefix(Int(result)) {
                    events[index] = unsafe Event(unsafe buffer[index])
                }
                return .success(Int(result))
            }
            return try outcome.get()
        }

        package static func wait(
            _ epoll: borrowing Linux.Kernel.Event.Poll,
            events: inout [Event],
            timeout: Swift.Duration?
        ) throws(Linux.Kernel.Event.Poll.Error) -> Int {
            return try wait(epoll, events: &events, timeout: milliseconds(timeout))
        }

        package static func milliseconds(_ timeout: Swift.Duration?) -> Int32 {
            guard let timeout else { return -1 }
            return Int32(clamping: timeout.attoseconds / 1_000_000_000_000_000)
        }
    }

#endif
