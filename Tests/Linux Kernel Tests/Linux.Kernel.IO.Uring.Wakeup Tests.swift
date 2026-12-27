#if os(Linux)
    import Cardinal
    import Error
    import ISO_9945_C_Library
    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_File
    @_spi(Syscall) @testable import Linux_Kernel
    #if canImport(Linux_Kernel_Shims)
        import Linux_Kernel_Shims
    #endif
    import Linux_Kernel_Reference_Shims
    import Testing

    extension Linux.Kernel.IO.Uring {
        @Suite(.enabled(if: Linux.Kernel.IO.Uring.isSupported, "needs io_uring")) struct `Ring Tests` {}
        @Suite struct `Value Tests` {}
    }

    private typealias Uring = Linux.Kernel.IO.Uring

    private func ring(_ entries: UInt = 2) throws(Linux.Kernel.IO.Uring.Error) -> Linux.Kernel.IO.Uring {
        var params = Uring.Params()
        let descriptor = try Uring.setup(entries: .init(_unchecked: Cardinal(entries)), params: &params)
        return try Uring(descriptor: descriptor, params: params)
    }

    private func major(_ device: dev_t) -> UInt32 {
        UInt32((device >> 8) & 0xFFF) | UInt32((device >> 32) & 0xFFFF_F000)
    }

    private func minor(_ device: dev_t) -> UInt32 {
        UInt32(device & 0xFF) | UInt32((device >> 12) & 0xFFFF_FF00)
    }

    extension Linux.Kernel.IO.Uring.`Ring Tests` {
        @Test func `a ring has room until its entries are taken, and holds them until they are flushed`() throws {
            var uring = try ring()
            #expect(uring.hasCapacity == true)
            for data in 1...2 as ClosedRange<UInt64> {
                uring.next.entry.nop(data: .init(_unchecked: data))
                uring.advance()
            }
            #expect(uring.hasCapacity == false)
            #expect(uring.pending == .init(_unchecked: 2))
            #expect(uring.flush() == .init(_unchecked: 2))
            #expect(uring.pending == .init(_unchecked: 0))
            #expect(uring.completionsAvailable == .init(_unchecked: 0))

            _ = try uring.enter(toSubmit: .init(_unchecked: 2), minComplete: .init(_unchecked: 2), flags: .getEvents)
            #expect(uring.hasCapacity == true)
            #expect(uring.completionsAvailable == .init(_unchecked: 2))
            _ = uring.drain(limit: 1) { _ in }
            #expect(uring.completionsAvailable == .init(_unchecked: 1))
        }

        @Test func `a wakeup's event descriptor counts its signals and the ring's completions`() throws {
            var uring = try ring()
            let wakeup = try uring.createWakeup()
            wakeup.signal()
            uring.next.entry.nop(data: 1)
            uring.advance()
            _ = try uring.enter(toSubmit: uring.flush(), minComplete: 1, flags: .getEvents)
            var descriptor = wakeup.eventfd()
            #expect(try descriptor.read() == 2)
        }

        @Test func `a second wakeup of one ring is refused`() throws {
            let uring = try ring()
            _ = try uring.createWakeup()
            do throws(Uring.Wakeup.Error) {
                _ = try uring.createWakeup()
                Issue.record("a ring takes one event descriptor")
            } catch {
                guard case .register(let code) = error else {
                    Issue.record("the event descriptor was made")
                    return
                }
                #expect(code == .posix(EBUSY))
            }
        }

        @Test func `a variable of one turns the ring off`() throws {
            let name = "LINUX_KERNEL_TESTS_URING_DISABLED"
            defer { unsafe unsetenv(name) }
            unsafe setenv(name, "1", 1)
            #expect(!Uring.isSupported(unless: name))
            unsafe setenv(name, "0", 1)
            #expect(Uring.isSupported(unless: name))
        }

        @Test func `statx through a ring says what stat says`() throws {
            let directory = try Directory()
            try directory.write("abcdefgh", to: "file")
            let path = "\(directory.path)/file"
            var expected = stat()
            try #require(unsafe stat(path, &expected) == 0)
            var times = swift_linux_file_times()
            try #require(unsafe swift_linux_file_times(path, &times) == 0)

            var uring = try ring()
            var result = Linux.Kernel.File.Statx()
            result.mask = .size
            #expect(result.mask == .size)
            var status: Int32 = -1
            try path.withCString { name in
                try withUnsafeMutablePointer(to: &result) { buffer in
                    unsafe uring.next.entry.statx(
                        target: .descriptor(AT_FDCWD),
                        path: name,
                        mask: [.basicStats, .birthTime, .mountId],
                        buffer: buffer,
                        data: 1,
                        flags: []
                    )
                    uring.advance()
                    _ = try uring.enter(toSubmit: uring.flush(), minComplete: 1, flags: .getEvents)
                    _ = uring.drain(limit: 1) { status = $0.result }
                }
            }
            try #require(status == 0)
            #expect(result.mask.isSuperset(of: .basicStats))
            #expect(result.size == 8)
            #expect(result.inode == UInt64(expected.st_ino))
            #expect(UInt32(result.mode) == expected.st_mode)
            #expect(result.permissions == .init(rawValue: UInt16(expected.st_mode & 0o7777)))
            #expect(result.uid.underlying == expected.st_uid)
            #expect(result.gid.underlying == expected.st_gid)
            #expect(result.linkCount == 1)
            #expect(result.blocks == UInt64(expected.st_blocks))
            #expect(result.blockSize == UInt32(expected.st_blksize))
            #expect(result.deviceMajor == major(expected.st_dev))
            #expect(result.deviceMinor == minor(expected.st_dev))
            #expect(result.rdevMajor == 0)
            #expect(result.rdevMinor == 0)
            #expect(result.attributes.isDisjoint(with: [.immutable, .append]))
            #expect(result.attributesMask.isSuperset(of: result.attributes))
            #expect(result.mask.contains(.mountId) == (result.mountId != 0))

            typealias Timestamp = Linux.Kernel.File.Statx.Timestamp
            func timestamp(_ time: swift_linux_time) -> Timestamp {
                Timestamp(seconds: time.seconds, nanoseconds: time.nanoseconds)
            }
            #expect(result.accessTime == timestamp(times.access))
            #expect(result.changeTime == timestamp(times.change))
            #expect(result.modificationTime == timestamp(times.modification))
            #expect(result.modificationTime.seconds == times.modification.seconds)
            #expect(result.modificationTime.nanoseconds == times.modification.nanoseconds)
            if result.mask.contains(.birthTime) { #expect(result.birthTime.seconds <= result.changeTime.seconds) }
        }
    }

    private func nanoseconds(_ count: Int64) -> Linux.Kernel.Time.Specification {
        Linux.Kernel.Time.Specification(seconds: 0, nanoseconds: count)
    }

    private func taken(_ uring: borrowing Linux.Kernel.IO.Uring) -> [UInt64] {
        var data: [UInt64] = []
        while let completion = uring.take() { data.append(completion.data.underlying) }
        return data
    }

    private func submitNops(_ uring: inout Linux.Kernel.IO.Uring, _ data: [UInt64]) {
        for value in data {
            uring.next.entry.nop(data: .init(_unchecked: value))
            uring.advance()
        }
    }

    extension Linux.Kernel.IO.Uring.`Ring Tests` {
        @Test(.timeLimit(.minutes(1))) func `a wait ends at its time limit`() throws {
            let uring = try ring()
            #expect(throws: Uring.Error.expired) {
                try uring.enter(toSubmit: 0, minComplete: 1, timeout: .milliseconds(20), flags: [])
            }
        }

        @Test(.timeLimit(.minutes(1))) func `a wait with a time limit ends by a completion`() throws {
            var uring = try ring()
            var delay = nanoseconds(20_000_000)
            try withUnsafePointer(to: &delay) { pointer in
                unsafe uring.next.entry.timeout(after: pointer, data: 7)
                uring.advance()
                _ = try uring.enter(toSubmit: uring.flush(), minComplete: 0, flags: [])
            }
            #expect(taken(uring) == [])
            _ = try uring.enter(toSubmit: 0, minComplete: 1, timeout: .seconds(60), flags: [])
            #expect(taken(uring) == [7])
        }

        @Test(.timeLimit(.minutes(1))) func `a call that submits says how much, not that its time ended`() throws {
            var uring = try ring()
            submitNops(&uring, [1])
            let submitted = try uring.enter(
                toSubmit: uring.flush(),
                minComplete: 2,
                timeout: .milliseconds(20),
                flags: []
            )
            #expect(submitted == 1)
            #expect(taken(uring) == [1])
        }

        @Test func `an unregistered event descriptor lets the ring take another`() throws {
            let uring = try ring()
            _ = try uring.createWakeup()
            try uring.unregisterEventfd()
            _ = try uring.createWakeup()
            try uring.unregisterEventfd()
            #expect(throws: Uring.Error.register(.posix(ENXIO))) { try uring.unregisterEventfd() }
        }

        @Test func `a file opened into a slot of the table is read from it, and the table is registered again`() throws {
            let directory = try Directory()
            try directory.write("abcdefgh", to: "file")
            var uring = try ring()
            try uring.register(emptyFiles: 2)
            #expect(throws: Uring.Error.register(.posix(EBUSY))) { try uring.register(emptyFiles: 2) }

            var opened: Int32 = -1
            try "\(directory.path)/file".withCString { path in
                unsafe uring.next.entry.openat(target: .descriptor(AT_FDCWD), path: path, slot: 1, data: 1)
                uring.advance()
                _ = try uring.enter(toSubmit: uring.flush(), minComplete: 1, flags: .getEvents)
                _ = uring.drain(limit: 1) { opened = $0.result }
            }
            try #require(opened == 0)

            var bytes = [UInt8](repeating: 0, count: 8)
            var read: Int32 = -1
            try bytes.withUnsafeMutableBytes { buffer in
                unsafe uring.next.entry.read(
                    target: .registered(1),
                    buffer: buffer.baseAddress!,
                    length: 8,
                    offset: 0,
                    data: 2
                )
                uring.advance()
                _ = try uring.enter(toSubmit: uring.flush(), minComplete: 1, flags: .getEvents)
                _ = uring.drain(limit: 1) { read = $0.result }
            }
            #expect(read == 8)
            #expect(bytes == Array("abcdefgh".utf8))

            try uring.unregisterFiles()
            let descriptors: [Int32] = [-1, 0]
            try uring.register(files: descriptors.span)
            try uring.unregisterFiles()
            #expect(throws: Uring.Error.register(.posix(ENXIO))) { try uring.unregisterFiles() }
        }

        @Test func `a ring says which operations the kernel supports`() throws {
            let uring = try ring()
            #expect(try uring.supports(.nop))
            #expect(try uring.supports(.read.standard))
            #expect(try !uring.supports(.init(rawValue: 255)))
        }

        @Test func `a made ring holds the features and setup flags the kernel reported`() throws {
            var params = Uring.Params(flags: .clamp)
            let descriptor = try Uring.setup(entries: 2, params: &params)
            let uring = try Uring(descriptor: descriptor, params: params)
            #expect(uring.features == params.features)
            #expect(uring.setupOptions == .clamp)
        }

        @Test func `a borrowed ring gives its completions, one at a time or drained`() throws {
            var uring = try ring()
            submitNops(&uring, [1, 2])
            _ = try uring.enter(toSubmit: uring.flush(), minComplete: 2, flags: .getEvents)
            #expect(taken(uring) == [1, 2])
            #expect(uring.take() == nil)
        }

        @Test func `a visitor that drains its own ring sees each completion once`() throws {
            var uring = try ring()
            submitNops(&uring, [1, 2])
            _ = try uring.enter(toSubmit: uring.flush(), minComplete: 2, flags: .getEvents)
            var data: [UInt64] = []
            let outer = uring.drain(limit: 2) { completion in
                data.append(completion.data.underlying)
                _ = uring.drain(limit: 2) { data.append($0.data.underlying) }
            }
            #expect(outer == 1)
            #expect(data == [1, 2])
            #expect(uring.completionsAvailable == 0)
        }

        @Test func `an entry made from the 64 bytes of a kernel entry is submitted`() throws {
            var raw = io_uring_sqe()
            raw.opcode = .init(Uring.Opcode.nop)
            raw.user_data = 9
            let bytes = withUnsafeBytes(of: raw) { unsafe $0.load(as: InlineArray<64, UInt8>.self) }

            var uring = try ring()
            uring.next.entry = .init(bytes: bytes)
            #expect(uring.next.entry.opcode == .nop)
            #expect(uring.next.entry.data == 9)
            uring.advance()
            _ = try uring.enter(toSubmit: uring.flush(), minComplete: 1, flags: .getEvents)
            let taken = uring.take()
            let completion = try #require(taken)
            #expect(completion.data == 9)
            #expect(completion.result == 0)
            #expect(completion.flags.rawValue == 0)
        }

        @Test func `an entry the kernel left behind is counted and can be submitted again`() throws {
            var uring = try ring()
            submitNops(&uring, [1, 2])
            #expect(uring.flush() == 2)
            #expect(uring.unconsumed == 2)
            #expect(try uring.enter(toSubmit: 1, minComplete: 0, flags: []) == 1)
            #expect(uring.unconsumed == 1)
            #expect(try uring.enter(toSubmit: uring.unconsumed, minComplete: 2, flags: .getEvents) == 1)
            #expect(uring.unconsumed == 0)
            #expect(taken(uring) == [1, 2])
        }
    }

    private func refusal(
        of descriptor: consuming ISO.`9945`.Kernel.Descriptor,
        params: Linux.Kernel.IO.Uring.Params
    ) -> Linux.Kernel.IO.Uring.Error? {
        do throws(Linux.Kernel.IO.Uring.Error) {
            _ = try Uring(descriptor: descriptor, params: params)
            return nil
        } catch {
            return error
        }
    }

    private func withoutDescriptors(_ body: () -> Void) {
        var limit = rlimit()
        unsafe getrlimit(__rlimit_resource_t(RLIMIT_NOFILE.rawValue), &limit)
        let before = limit
        limit.rlim_cur = 0
        unsafe setrlimit(__rlimit_resource_t(RLIMIT_NOFILE.rawValue), &limit)
        body()
        limit = before
        unsafe setrlimit(__rlimit_resource_t(RLIMIT_NOFILE.rawValue), &limit)
    }

    extension Linux.Kernel.IO.Uring.`Ring Tests` {
        @Test func `a ring is not made with the parameters of another ring`() throws {
            var small = Uring.Params()
            var large = Uring.Params()
            let few = try Uring.setup(entries: 2, params: &small)
            let many = try Uring.setup(entries: 8, params: &large)
            let manyRefusal = refusal(of: many, params: small)
            #expect(manyRefusal == .setup(.EINVAL))
            let fewRefusal = refusal(of: few, params: large)
            #expect(fewRefusal == .setup(.EINVAL))
        }

        @Test(arguments: [1 << 10, 1 << 11, 1 << 16] as [UInt32])
        func `a ring whose entries lie otherwise in memory is refused`(layout: UInt32) throws {
            var params = Uring.Params()
            let descriptor = try Uring.setup(entries: 2, params: &params)
            params.flags.insert(.init(rawValue: layout))
            let descriptorRefusal = refusal(of: descriptor, params: params)
            #expect(descriptorRefusal == .setup(.EINVAL))
        }

        @Test func `a ring whose queues are mapped apart gives its completions`() throws {
            var raw = io_uring_params()
            let descriptor = unsafe swift_io_uring_setup(2, &raw)
            try #require(descriptor >= 0)
            raw.features &= ~Uring.Params.Features.singleMmap.rawValue
            var uring = try Uring(descriptor: .init(_rawValue: descriptor), params: .init(raw))
            submitNops(&uring, [1, 2])
            _ = try uring.enter(toSubmit: uring.flush(), minComplete: 2, flags: .getEvents)
            #expect(taken(uring) == [1, 2])
        }

        @Test(arguments: [false, true])
        func `one mapping reaches as far as the farther queue, and two hold a queue each`(isShared: Bool) throws {
            var raw = io_uring_params()
            let descriptor = unsafe swift_io_uring_setup(2, &raw)
            try #require(descriptor >= 0)
            if !isShared { raw.features &= ~Uring.Params.Features.singleMmap.rawValue }
            raw.cq_off.cqes = 1 << 20
            let uring = try Uring(descriptor: .init(_rawValue: descriptor), params: .init(raw))

            let submissions = Int(raw.sq_off.array) + 2 * 4
            let completions = (1 << 20) + 4 * 16
            #expect(uring.sqRing.size == (isShared ? completions : submissions))
            let distance = unsafe uring.cqHead - uring.sqHead
            #expect((distance == (Int(raw.cq_off.head) - Int(raw.sq_off.head)) / 4) == isShared)
        }

        @Test func `a ring is not made with parameters no ring reported`() throws {
            var params = Uring.Params()
            let descriptor = try Uring.setup(entries: 2, params: &params)
            let refused = refusal(of: descriptor, params: .init())
            #expect(refused == .setup(.EINVAL))
        }

        @Test func `a ring of the largest numbers is refused`() throws {
            var raw = io_uring_params()
            let descriptor = unsafe swift_io_uring_setup(2, &raw)
            try #require(descriptor >= 0)
            raw.sq_entries = .max
            raw.cq_entries = .max
            raw.sq_off.array = .max
            raw.cq_off.cqes = .max
            let refused = refusal(of: .init(_rawValue: descriptor), params: .init(raw)) != nil
            #expect(refused)
        }

        @Test func `the largest group of buffers can be made`() throws {
            let buffers = try Uring.Buffer.Ring(entries: .maximum)
            #expect(buffers.mapping.size == 32768 * 16)
        }

        @Test func `a group of buffers is registered once and unregistered once`() throws {
            let uring = try ring()
            let count = try #require(Uring.Buffer.Ring.Count(4))
            let buffers = try Uring.Buffer.Ring(entries: count)
            try uring.register(buffers, group: 3)
            #expect(throws: Uring.Error.register(.posix(EEXIST))) { try uring.register(buffers, group: 3) }
            try uring.unregister(group: 3)
            #expect(throws: Uring.Error.self) { try uring.unregister(group: 3) }
        }

        @Test(.timeLimit(.minutes(1))) func `a count past 32 bits asks for all there is`() throws {
            var params = Uring.Params()
            #expect(throws: Uring.Error.setup(.EINVAL)) {
                _ = try Uring.setup(entries: .init(_unchecked: Cardinal(UInt.max)), params: &params)
            }
            var uring = try ring()
            submitNops(&uring, [1, 2])
            _ = uring.flush()
            #expect(try uring.enter(toSubmit: .init(_unchecked: Cardinal(UInt.max)), minComplete: 0, flags: []) == 2)
            submitNops(&uring, [3])
            _ = uring.flush()
            #expect(
                try uring.enter(
                    toSubmit: .init(_unchecked: Cardinal(UInt.max)),
                    minComplete: .init(_unchecked: Cardinal(UInt.max)),
                    timeout: .milliseconds(1),
                    flags: []
                ) == 1
            )
            #expect(taken(uring) == [1, 2, 3])
        }

        @Test func `a table with more slots than the kernel allows is refused`() throws {
            let uring = try ring()
            #expect(throws: Uring.Error.register(.EMFILE)) {
                try uring.register(emptyFiles: .init(_unchecked: Cardinal(UInt.max)))
            }
            var descriptor: Int32 = -1
            withUnsafePointer(to: &descriptor) { pointer in
                let files = unsafe Span(_unsafeStart: pointer, count: Int(UInt32.max) + 2)
                #expect(throws: Uring.Error.register(.EMFILE)) { try uring.register(files: files) }
            }
            let segment = unsafe ISO.`9945`.Kernel.IO.Vector.Segment(base: nil, length: .zero)
            withUnsafePointer(to: segment) { pointer in
                let buffers = unsafe UnsafeBufferPointer(start: pointer, count: Int(UInt32.max) + 2)
                #expect(throws: Uring.Error.register(.EINVAL)) { try unsafe uring.register(buffers: buffers) }
            }
        }

        @Test(arguments: [2, .max - 2, .max - 1, .max] as [UInt32])
        func `a file is not opened into a slot past the table`(slot: UInt32) throws {
            var uring = try ring()
            try uring.register(emptyFiles: 2)
            try "/dev/null".withCString { path in
                unsafe uring.next.entry.openat(target: .descriptor(AT_FDCWD), path: path, slot: slot, data: 1)
                uring.advance()
                _ = try uring.enter(toSubmit: uring.flush(), minComplete: 1, flags: .getEvents)
            }
            let taken = uring.take()
            #expect(taken?.errorCode == .EINVAL)
        }

        @Test(.timeLimit(.minutes(1))) func `a descriptor that is no ring is refused by the kernel`() throws {
            let uring = try ring()
            let null = ISO.`9945`.Kernel.Descriptor(_rawValue: unsafe open("/dev/null", O_RDONLY))
            try #require(dup2(null._rawValue, uring.ringDescriptor._rawValue) >= 0)
            #expect(throws: Uring.Error.register(.posix(EOPNOTSUPP))) { try uring.supports(.nop) }
            #expect(throws: Uring.Error.enter(.posix(EOPNOTSUPP))) {
                try uring.enter(toSubmit: 0, minComplete: 0, flags: [])
            }
        }

        @Test(.timeLimit(.minutes(1))) func `a signal interrupts a wait`() async {
            await #expect(processExitsWith: .success) {
                signal(SIGALRM) { _ in }
                var alarm = sigset_t()
                unsafe sigemptyset(&alarm)
                unsafe sigaddset(&alarm, SIGALRM)
                unsafe pthread_sigmask(SIG_UNBLOCK, &alarm, nil)
                var sender = pthread_t()
                unsafe pthread_create(
                    &sender,
                    nil,
                    { waiter in
                        while true {
                            pthread_kill(pthread_t(UInt(bitPattern: waiter)), SIGALRM)
                            usleep(1000)
                        }
                    },
                    UnsafeMutableRawPointer(bitPattern: UInt(pthread_self()))
                )
                let uring = try ring()
                #expect(throws: Linux.Kernel.IO.Uring.Error.interrupted) {
                    try uring.enter(toSubmit: 0, minComplete: 1, flags: .getEvents)
                }
            }
        }

        @Test(.timeLimit(.minutes(1))) func `a process without room for descriptors has no ring and no wakeup`() async {
            await #expect(processExitsWith: .success) {
                let uring = try ring()
                var supported = true
                var refusal: Linux.Kernel.IO.Uring.Wakeup.Error?
                withoutDescriptors {
                    supported = Linux.Kernel.IO.Uring.isSupported(unless: "LINUX_KERNEL_TESTS_URING_DISABLED")
                    do throws(Linux.Kernel.IO.Uring.Wakeup.Error) { _ = try uring.createWakeup() } catch { refusal = error }
                }
                #expect(!supported)
                guard case .eventfd(let code) = refusal else {
                    Issue.record("the event descriptor was made")
                    return
                }
                #expect(code == .EMFILE)
            }
        }
    }

    extension Linux.Kernel.IO.Uring.`Value Tests` {
        @Test func `rings are supported where the kernel makes one`() {
            var raw = io_uring_params()
            let descriptor = ISO.`9945`.Kernel.Descriptor(_rawValue: unsafe swift_io_uring_setup(1, &raw))
            #expect(Uring.isSupported == (descriptor._rawValue >= 0))
        }

        @Test func `features contain what they were made of`() {
            typealias Features = Linux.Kernel.IO.Uring.Params.Features
            let features = Features(rawValue: Features.singleMmap.rawValue | 1 << 1)
            #expect(features.contains(.singleMmap))
            #expect(!features.contains(.init(rawValue: 1 << 2)))
            #expect(!features.contains(.init(rawValue: 1 << 2 | 1 << 1)))
        }

        @Test func `closing a descriptor that is not open leaves the ones that are`() throws {
            let counter = try Linux.Kernel.Event.Descriptor.create()
            Uring.close(.invalid)
            #expect(fcntl(counter.descriptor._rawValue, F_GETFD) == FD_CLOEXEC)
        }

        @Test(.timeLimit(.minutes(1))) func `closing a descriptor ends its pipe`() throws {
            let pipe = try Linux.Kernel.Pipe.pipe2(flags: .closeOnExec) as (read: Int32, write: Int32)
            let reader = ISO.`9945`.Kernel.Descriptor(_rawValue: pipe.read)
            Uring.close(ISO.`9945`.Kernel.Descriptor(_rawValue: pipe.write))
            var byte: UInt8 = 0
            #expect(unsafe read(reader._rawValue, &byte, 1) == 0)
        }

        @Test func `an error gives the kernel's code`() {
            #expect(Uring.Error.setup(.posix(ENOMEM)).code == .posix(ENOMEM))
            #expect(Uring.Error.enter(.posix(EBADF)).code == .posix(EBADF))
            #expect(Uring.Error.register(.posix(EBUSY)).code == .posix(EBUSY))
            #expect(Uring.Error.interrupted.code == .posix(EINTR))
            #expect(Uring.Error.expired.code == .posix(ETIME))
        }

        private static func completion(result: Int32, flags: UInt32) -> io_uring_cqe {
            var completion = io_uring_cqe()
            completion.res = result
            completion.flags = flags
            return completion
        }

        @Test func `a completion gives its bytes only when it succeeded, and says whether more follow`() {
            let success = Uring.Completion.Queue.Entry(Self.completion(result: 512, flags: 2))
            #expect(success.bytes.transferred == 512)
            #expect(success.hasMore)
            let failure = Uring.Completion.Queue.Entry(Self.completion(result: -EIO, flags: 0))
            #expect(failure.bytes.transferred == nil)
            #expect(!failure.hasMore)
            #expect(success.errorCode == nil)
            #expect(failure.errorCode == .posix(EIO))
        }

        @Test func `a length is taken from a buffer, a span or a file size`() {
            var bytes = [UInt8](repeating: 0, count: 12)
            bytes.withUnsafeBytes { #expect(unsafe Uring.Length($0) == 12) }
            bytes.withUnsafeMutableBytes { #expect(unsafe Uring.Length($0) == 12) }
            #expect(Uring.Length(bytes.span) == 12)
            let span = bytes.mutableSpan
            #expect(Uring.Length(span) == 12)
            #expect(Uring.Length(ISO.`9945`.Kernel.File.Size(4096)) == 4096)
        }

        @Test func `a file size out of range is clamped to a length`() {
            #expect(Uring.Length(ISO.`9945`.Kernel.File.Size(Int64(UInt32.max) + 1)).underlying == .max)
            #expect(Uring.Length(ISO.`9945`.Kernel.File.Size(-1)) == .zero)
        }

        @Test func `a futex wait entry has the kernel's layout`() {
            let entry = Linux.Kernel.Futex.Wait.Entry(
                value: 1,
                address: 2,
                flags: UInt32(Linux.Kernel.Futex.Options.privateFlag)
            )
            withUnsafeBytes(of: entry) { bytes in
                #expect(bytes.count == 24)
                #expect(unsafe bytes.load(as: UInt64.self) == 1)
                #expect(unsafe bytes.load(fromByteOffset: 8, as: UInt64.self) == 2)
                #expect(unsafe bytes.load(fromByteOffset: 16, as: UInt64.self) == 128)
            }
        }

        @Test func `registration opcodes keep the kernel's numbers`() {
            typealias Opcode = Linux.Kernel.IO.Uring.Register.Opcode
            #expect(Opcode.restriction.register.rawValue == 11)
            #expect(Opcode.worker.affinity.register.rawValue == 17)
            #expect(Opcode.worker.max.rawValue == 19)
            #expect(Opcode.rings.descriptor.register.rawValue == 20)
            #expect(Opcode.cancel.synchronous.rawValue == 24)
            #expect(Opcode.files.alloc.range.rawValue == 25)
            #expect(Opcode.napi.register.rawValue == 27)
            #expect(Opcode.clock.register.rawValue == 29)
        }
    }
#endif
