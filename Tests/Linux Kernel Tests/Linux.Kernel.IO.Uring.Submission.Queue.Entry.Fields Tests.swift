#if os(Linux)
    import Standard_Library_Extensions_Test_Support
    import Testing

    import ISO_9945_C_Library
    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Process
    import ISO_9945_Kernel_Signal
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    @_spi(Syscall) @testable import Linux_Kernel
    #if canImport(Linux_Kernel_Shims)
        import Linux_Kernel_Shims
    #endif

    private typealias Kernel = Linux.Kernel
    private typealias Entry = Linux.Kernel.IO.Uring.Submission.Queue.Entry

    private struct Fields: Equatable {
        var opcode: UInt8
        var flags: UInt8 = 0
        var ioprio: UInt16 = 0
        var fd: Int32 = 0
        var off: UInt64 = 0
        var addr: UInt64 = 0
        var len: UInt32 = 0
        var rw: UInt32 = 0
        var data: UInt64 = 0
        var buffer: UInt16 = 0
        var personality: UInt16 = 0
        var splice: Int32 = 0
        var addr3: UInt64 = 0
    }

    extension Fields {
        init(_ entry: borrowing Linux.Kernel.IO.Uring.Submission.Queue.Entry) {
            self = withUnsafeBytes(of: entry.cValue) { bytes in
                unsafe Fields(
                    opcode: bytes.load(fromByteOffset: 0, as: UInt8.self),
                    flags: bytes.load(fromByteOffset: 1, as: UInt8.self),
                    ioprio: bytes.load(fromByteOffset: 2, as: UInt16.self),
                    fd: bytes.load(fromByteOffset: 4, as: Int32.self),
                    off: bytes.load(fromByteOffset: 8, as: UInt64.self),
                    addr: bytes.load(fromByteOffset: 16, as: UInt64.self),
                    len: bytes.load(fromByteOffset: 24, as: UInt32.self),
                    rw: bytes.load(fromByteOffset: 28, as: UInt32.self),
                    data: bytes.load(fromByteOffset: 32, as: UInt64.self),
                    buffer: bytes.load(fromByteOffset: 40, as: UInt16.self),
                    personality: bytes.load(fromByteOffset: 42, as: UInt16.self),
                    splice: bytes.load(fromByteOffset: 44, as: Int32.self),
                    addr3: bytes.load(fromByteOffset: 48, as: UInt64.self)
                )
            }
        }
    }

    private func pointer<T>(_ address: Int, to type: T.Type = T.self) -> UnsafePointer<T> {
        unsafe UnsafePointer(bitPattern: address)!
    }

    private func mutable<T>(_ address: Int, to type: T.Type = T.self) -> UnsafeMutablePointer<T> {
        unsafe UnsafeMutablePointer(bitPattern: address)!
    }

    private func raw(_ address: Int) -> UnsafeRawPointer {
        unsafe UnsafeRawPointer(bitPattern: address)!
    }

    private func rawMutable(_ address: Int) -> UnsafeMutableRawPointer {
        unsafe UnsafeMutableRawPointer(bitPattern: address)!
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry {
        @Suite struct `Fields Tests` {}
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry.`Fields Tests` {
        @Test func `priority and personality have their own fields`() {
            var entry = Entry()
            entry.priority = Kernel.IO.Priority(rawValue: 0x2003)
            entry.personality = Kernel.IO.Uring.Personality.ID(_unchecked: 5)
            #expect(Fields(entry) == Fields(opcode: 0, ioprio: 0x2003, personality: 5))
            #expect(entry.priority == Kernel.IO.Priority(rawValue: 0x2003))
            #expect(entry.personality == Kernel.IO.Uring.Personality.ID(_unchecked: 5))
        }

        @Test func `an allocated target asks for any free slot of the file table`() {
            var entry = Entry()
            entry.close(target: .allocate, data: 1)
            #expect(Fields(entry) == Fields(opcode: 19, flags: 1, fd: -1, data: 1))
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry.`Fields Tests` {
        @Test func `connect and bind carry the address and its length`() {
            var entry = Entry()
            unsafe entry.connect(target: .descriptor(3), address: pointer(0x1000), length: 28, data: 1)
            #expect(Fields(entry) == Fields(opcode: 16, fd: 3, off: 28, addr: 0x1000, data: 1))

            unsafe entry.bind(target: .descriptor(4), address: pointer(0x2000), length: 16, data: 2)
            #expect(Fields(entry) == Fields(opcode: 56, fd: 4, off: 16, addr: 0x2000, data: 2))
        }

        @Test func `a socket is made, listens, accepts and shuts down by its own fields`() {
            var entry = Entry()
            entry.socket(domain: .init(rawValue: 2), kind: .init(rawValue: 1), data: 1, flags: .init(rawValue: 0x800))
            #expect(Fields(entry) == Fields(opcode: 45, fd: 2, off: 1, rw: 0x800, data: 1))

            entry.listen(target: .descriptor(3), backlog: 128, data: 2)
            #expect(Fields(entry) == Fields(opcode: 57, fd: 3, off: 128, data: 2))

            unsafe entry.accept(
                target: .descriptor(3),
                addr: mutable(0x1000),
                length: mutable(0x2000),
                data: 3,
                flags: .init(rawValue: 0x800)
            )
            #expect(Fields(entry) == Fields(opcode: 13, fd: 3, off: 0x2000, addr: 0x1000, rw: 0x800, data: 3))

            entry.shutdown(target: .descriptor(4), how: .both, data: 4)
            #expect(Fields(entry) == Fields(opcode: 34, fd: 4, len: 2, data: 4))
        }

        @Test func `a receive and a repeated read take their buffer from a group`() {
            var entry = Entry()
            entry.recv(target: .descriptor(3), length: 32, bufferGroup: 7, data: 1, flags: .init(rawValue: 0x40))
            #expect(Fields(entry) == Fields(opcode: 27, flags: 32, fd: 3, len: 32, rw: 0x40, data: 1, buffer: 7))

            entry.read(target: .descriptor(4), length: 16, offset: 8, bufferGroup: 9, data: 2)
            #expect(Fields(entry) == Fields(opcode: 49, flags: 32, fd: 4, off: 8, len: 16, data: 2, buffer: 9))
        }

        @Test func `send and receive carry the buffer, its length and the message flags`() {
            var entry = Entry()
            unsafe entry.send(target: .descriptor(3), buffer: raw(0x1000), length: 64, data: 1, flags: .init(rawValue: 0x40))
            #expect(Fields(entry) == Fields(opcode: 26, fd: 3, addr: 0x1000, len: 64, rw: 0x40, data: 1))

            unsafe entry.recv(target: .descriptor(3), buffer: rawMutable(0x2000), length: 32, data: 2, flags: .init(rawValue: 0x2))
            #expect(Fields(entry) == Fields(opcode: 27, fd: 3, addr: 0x2000, len: 32, rw: 0x2, data: 2))
        }

        @Test func `a message header is one element at its address`() {
            var entry = Entry()
            unsafe entry.send(target: .descriptor(3), message: pointer(0x1000), data: 1, flags: .init(rawValue: 0x40))
            #expect(Fields(entry) == Fields(opcode: 9, fd: 3, addr: 0x1000, len: 1, rw: 0x40, data: 1))

            unsafe entry.recv(target: .descriptor(3), message: mutable(0x2000), data: 2, flags: .init(rawValue: 0x2))
            #expect(Fields(entry) == Fields(opcode: 10, fd: 3, addr: 0x2000, len: 1, rw: 0x2, data: 2))
        }

        @Test func `a send without a copy puts the transfer options in the priority field`() {
            var entry = Entry()
            unsafe entry.send(
                transfer: .init(rawValue: 8),
                target: .descriptor(3),
                buffer: raw(0x1000),
                length: 64,
                data: 1,
                flags: .init(rawValue: 0x40)
            )
            #expect(Fields(entry) == Fields(opcode: 47, ioprio: 8, fd: 3, addr: 0x1000, len: 64, rw: 0x40, data: 1))

            unsafe entry.send(
                transfer: .init(rawValue: 8),
                target: .descriptor(3),
                message: pointer(0x2000),
                data: 2,
                flags: .init(rawValue: 0x40)
            )
            #expect(Fields(entry) == Fields(opcode: 48, ioprio: 8, fd: 3, addr: 0x2000, len: 1, rw: 0x40, data: 2))
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry.`Fields Tests` {
        @Test func `vectored reads and writes carry the segments' address and count`() {
            let vectors = unsafe UnsafeBufferPointer<ISO.`9945`.Kernel.IO.Vector.Segment>(start: pointer(0x1000), count: 3)
            var entry = Entry()
            unsafe entry.read(target: .descriptor(3), vectors: vectors, offset: 512, data: 1)
            #expect(Fields(entry) == Fields(opcode: 1, fd: 3, off: 512, addr: 0x1000, len: 3, data: 1))

            unsafe entry.write(target: .descriptor(3), vectors: vectors, offset: 512, data: 2)
            #expect(Fields(entry) == Fields(opcode: 2, fd: 3, off: 512, addr: 0x1000, len: 3, data: 2))
        }

        @Test func `fixed writes and vectored fixed transfers name the registered buffer`() {
            let vectors = unsafe UnsafeBufferPointer<ISO.`9945`.Kernel.IO.Vector.Segment>(start: pointer(0x1000), count: 3)
            var entry = Entry()
            unsafe entry.write(target: .descriptor(3), buffer: raw(0x2000), length: 64, offset: 8, bufferIndex: 5, data: 1)
            #expect(Fields(entry) == Fields(opcode: 5, fd: 3, off: 8, addr: 0x2000, len: 64, data: 1, buffer: 5))

            unsafe entry.read(target: .descriptor(3), vectors: vectors, offset: 8, bufferIndex: 5, data: 2)
            #expect(Fields(entry) == Fields(opcode: 60, fd: 3, off: 8, addr: 0x1000, len: 3, data: 2, buffer: 5))

            unsafe entry.write(target: .descriptor(3), vectors: vectors, offset: 8, bufferIndex: 5, data: 3)
            #expect(Fields(entry) == Fields(opcode: 61, fd: 3, off: 8, addr: 0x1000, len: 3, data: 3, buffer: 5))
        }

        @Test func `splice and tee name their source beside their target`() throws {
            let pipe = try Kernel.Pipe.pipe2(flags: .init(rawValue: O_CLOEXEC)) as (read: Int32, write: Int32)
            let source = ISO.`9945`.Kernel.Descriptor(_rawValue: pipe.read)
            _ = ISO.`9945`.Kernel.Descriptor(_rawValue: pipe.write)
            var entry = Entry()
            entry.splice(
                target: .descriptor(4),
                source: source,
                offsets: (input: 16, output: 32),
                length: 64,
                data: 1,
                flags: .init(rawValue: 1)
            )
            #expect(
                Fields(entry)
                    == Fields(opcode: 30, fd: 4, off: 32, addr: 16, len: 64, rw: 1, data: 1, splice: source._rawValue)
            )

            entry.tee(target: .descriptor(4), source: source, length: 64, data: 2, flags: .init(rawValue: 2))
            #expect(Fields(entry) == Fields(opcode: 33, fd: 4, len: 64, rw: 2, data: 2, splice: source._rawValue))
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry.`Fields Tests` {
        @Test func `openat joins the access to the options and carries the permissions`() {
            var entry = Entry()
            unsafe entry.openat(
                target: .descriptor(AT_FDCWD),
                path: pointer(0x1000),
                access: .writeOnly,
                mode: .init(rawValue: 0o640),
                data: 1,
                options: .init(rawValue: O_CREAT)
            )
            #expect(
                Fields(entry)
                    == Fields(opcode: 18, fd: AT_FDCWD, addr: 0x1000, len: 0o640, rw: UInt32(O_WRONLY | O_CREAT), data: 1)
            )
        }

        @Test func `openat2 carries the request's address and size`() {
            var entry = Entry()
            unsafe entry.openat2(target: .descriptor(3), path: pointer(0x1000), how: pointer(0x2000), data: 1)
            #expect(Fields(entry) == Fields(opcode: 28, fd: 3, off: 0x2000, addr: 0x1000, len: 24, data: 1))
        }

        @Test func `statx carries the mask, the flags and the result's address`() {
            var entry = Entry()
            unsafe entry.statx(
                target: .descriptor(3),
                path: pointer(0x1000),
                mask: .init(rawValue: 0x7FF),
                buffer: mutable(0x2000),
                data: 1,
                flags: .init(rawValue: 0x100)
            )
            #expect(Fields(entry) == Fields(opcode: 21, fd: 3, off: 0x2000, addr: 0x1000, len: 0x7FF, rw: 0x100, data: 1))
        }

        @Test func `renaming and linking carry both directories and both paths`() {
            var entry = Entry()
            unsafe entry.renameat(
                target: .descriptor(3),
                oldPath: pointer(0x1000),
                newDirFd: AT_FDCWD,
                newPath: pointer(0x2000),
                data: 1,
                flags: .exchange
            )
            let directory = UInt32(bitPattern: AT_FDCWD)
            #expect(Fields(entry) == Fields(opcode: 35, fd: 3, off: 0x2000, addr: 0x1000, len: directory, rw: 2, data: 1))

            unsafe entry.linkat(
                target: .descriptor(3),
                oldPath: pointer(0x1000),
                newDirFd: AT_FDCWD,
                newPath: pointer(0x2000),
                data: 2,
                flags: .init(rawValue: 0x400)
            )
            #expect(Fields(entry) == Fields(opcode: 39, fd: 3, off: 0x2000, addr: 0x1000, len: directory, rw: 0x400, data: 2))

            unsafe entry.symlinkat(target: .descriptor(3), linkTarget: pointer(0x1000), linkPath: pointer(0x2000), data: 3)
            #expect(Fields(entry) == Fields(opcode: 38, fd: 3, off: 0x2000, addr: 0x1000, data: 3))
        }

        @Test(
            arguments: [
                (Kernel.IO.Uring.File.Allocate.allocate(), 0),
                (.allocate(keepSize: true), 0x01),
                (.punch, 0x03),
                (.collapse, 0x08),
                (.zero(), 0x10),
                (.zero(keepSize: true), 0x11),
                (.insert, 0x20),
                (.unshare, 0x40),
            ] as [(Linux.Kernel.IO.Uring.File.Allocate, UInt32)]
        )
        func `fallocate carries the length in the address field and the mode in the length field`(
            mode: Linux.Kernel.IO.Uring.File.Allocate,
            bits: UInt32
        ) {
            var entry = Entry()
            entry.fallocate(target: .descriptor(3), mode: mode, offset: 4096, length: 8192, data: 1)
            #expect(Fields(entry) == Fields(opcode: 17, fd: 3, off: 4096, addr: 8192, len: bits, data: 1))
        }

        @Test func `truncating, advising, unlinking and making a directory name their target`() {
            var entry = Entry()
            entry.ftruncate(target: .descriptor(3), length: 4096, data: 1)
            #expect(Fields(entry) == Fields(opcode: 55, fd: 3, off: 4096, data: 1))

            entry.fadvise(target: .descriptor(4), offset: 512, length: 1024, advice: .init(rawValue: 3), data: 2)
            #expect(Fields(entry) == Fields(opcode: 24, fd: 4, off: 512, len: 1024, rw: 3, data: 2))

            unsafe entry.unlinkat(target: .descriptor(5), path: pointer(0x1000), data: 3, flags: .init(rawValue: 0x200))
            #expect(Fields(entry) == Fields(opcode: 36, fd: 5, addr: 0x1000, rw: 0x200, data: 3))

            unsafe entry.mkdirat(target: .descriptor(6), path: pointer(0x2000), mode: 0o755, data: 4)
            #expect(Fields(entry) == Fields(opcode: 37, fd: 6, addr: 0x2000, len: 0o755, data: 4))
        }

        @Test func `a range sync carries the range and its flags`() {
            var entry = Entry()
            entry.sync(target: .descriptor(3), offset: 4096, length: 512, data: 1, flags: .init(rawValue: 2))
            #expect(Fields(entry) == Fields(opcode: 8, fd: 3, off: 4096, len: 512, rw: 2, data: 1))
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry.`Fields Tests` {
        @Test(.hang) func `epoll control and epoll wait carry the event's address`() throws {
            let watched = try Kernel.Event.Descriptor.create()
            var entry = Entry()
            unsafe entry.epoll(
                target: .descriptor(3),
                descriptor: watched.descriptor,
                operation: .modify,
                event: mutable(0x1000),
                data: 1
            )
            let descriptor = UInt64(watched.descriptor._rawValue)
            #expect(Fields(entry) == Fields(opcode: 29, fd: 3, off: descriptor, addr: 0x1000, len: 3, data: 1))

            unsafe entry.epoll(target: .descriptor(3), events: mutable(0x2000), maxEvents: 8, data: 2)
            #expect(Fields(entry) == Fields(opcode: 59, fd: 3, addr: 0x2000, len: 8, data: 2))
        }

        @Test func `a timeout names no descriptor`() {
            var entry = Entry()
            unsafe entry.timeout(after: pointer(0x1000), count: 3, data: 1)
            #expect(Fields(entry) == Fields(opcode: 11, fd: -1, off: 3, addr: 0x1000, len: 1, data: 1))

            unsafe entry.timeout(deadline: pointer(0x1000), count: 3, data: 2)
            #expect(Fields(entry) == Fields(opcode: 11, fd: -1, off: 3, addr: 0x1000, len: 1, rw: 1, data: 2))

            unsafe entry.timeout(update: 9, after: pointer(0x2000), data: 3)
            #expect(Fields(entry) == Fields(opcode: 12, fd: -1, off: 0x2000, addr: 9, rw: 2, data: 3))
        }

        @Test func `a message and a command name the ring and the target they go to`() {
            var entry = Entry()
            entry.message(ring: 5, value: 42, targetData: 9, data: 1, flags: .init(rawValue: 1))
            #expect(Fields(entry) == Fields(opcode: 40, fd: 5, off: 9, len: 42, rw: 1, data: 1))

            entry.command(target: .descriptor(3), op: 7, data: 2)
            #expect(Fields(entry) == Fields(opcode: 46, fd: 3, off: 7, data: 2))
        }

        @Test func `a wait for several futexes and a wait for a process carry their flags`() {
            var entry = Entry()
            unsafe entry.futex(wait: pointer(0x1000), count: 2, data: 1, flags: .init(rawValue: 4))
            #expect(Fields(entry) == Fields(opcode: 53, addr: 0x1000, len: 2, rw: 4, data: 1))

            unsafe entry.waitid(
                options: .init(rawValue: 4),
                kind: .init(rawValue: 1),
                id: .init(77),
                info: mutable(0x2000),
                data: 2,
                flags: .init(rawValue: 8)
            )
            #expect(Fields(entry) == Fields(opcode: 50, fd: 77, off: 0x2000, len: 1, rw: 8, data: 2, splice: 4))
        }

        @Test func `a linked timeout is absolute only for a deadline`() {
            var entry = Entry()
            unsafe entry.timeout(link: pointer(0x1000), clock: .realtime, data: 1)
            #expect(
                Fields(entry) == Fields(opcode: 15, fd: -1, addr: 0x1000, len: 1, rw: IORING_TIMEOUT_REALTIME, data: 1)
            )

            unsafe entry.timeout(linkDeadline: pointer(0x1000), data: 2)
            #expect(Fields(entry) == Fields(opcode: 15, fd: -1, addr: 0x1000, len: 1, rw: IORING_TIMEOUT_ABS, data: 2))
        }

        @Test func `poll is edge triggered and single unless asked otherwise`() {
            var entry = Entry()
            entry.poll(target: .descriptor(3), events: [.in, .out], data: 1)
            #expect(Fields(entry) == Fields(opcode: 6, fd: 3, rw: 5, data: 1))

            entry.poll(target: .descriptor(3), events: .in, delivery: .multishot, trigger: .level, data: 2)
            #expect(Fields(entry) == Fields(opcode: 6, fd: 3, len: 9, rw: 1, data: 2))
        }

        @Test func `waitid carries the process, the kind, the options and the result's address`() {
            var entry = Entry()
            unsafe entry.waitid(
                options: .init(rawValue: 4),
                kind: .init(rawValue: 1),
                id: .init(77),
                info: mutable(0x1000),
                data: 1,
                flags: []
            )
            #expect(Fields(entry) == Fields(opcode: 50, fd: 77, off: 0x1000, len: 1, data: 1, splice: 4))
        }

        @Test func `futex operations carry the word's address, the value and the mask`() {
            var entry = Entry()
            unsafe entry.futex(wait: pointer(0x1000), value: 7, mask: 0xFF, data: 1, flags: .init(rawValue: 2))
            #expect(Fields(entry) == Fields(opcode: 51, off: 7, addr: 0x1000, rw: 2, data: 1, addr3: 0xFF))

            unsafe entry.futex(wake: pointer(0x1000), value: 1, mask: 0xFF, data: 2, flags: .init(rawValue: 2))
            #expect(Fields(entry) == Fields(opcode: 52, off: 1, addr: 0x1000, rw: 2, data: 2, addr3: 0xFF))

            unsafe entry.futex(wait: pointer(0x2000), count: 3, data: 3, flags: [])
            #expect(Fields(entry) == Fields(opcode: 53, addr: 0x2000, len: 3, data: 3))
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry.`Fields Tests` {
        @Test(
            arguments: [
                (Kernel.IO.Uring.File.Xattr.Disposition.createOrReplace, 0),
                (.createOnly, 1),
                (.replaceOnly, 2),
            ] as [(Linux.Kernel.IO.Uring.File.Xattr.Disposition, UInt32)]
        )
        func `setting an attribute carries the name, the value and whether it may exist`(
            disposition: Linux.Kernel.IO.Uring.File.Xattr.Disposition,
            bits: UInt32
        ) {
            var entry = Entry()
            unsafe entry.fsetxattr(
                target: .descriptor(3),
                name: pointer(0x1000),
                value: raw(0x2000),
                length: 5,
                disposition: disposition,
                data: 1
            )
            #expect(Fields(entry) == Fields(opcode: 41, fd: 3, off: 0x2000, addr: 0x1000, len: 5, rw: bits, data: 1))

            unsafe entry.setxattr(
                name: pointer(0x1000),
                value: raw(0x2000),
                path: pointer(0x3000),
                length: 5,
                disposition: disposition,
                data: 2
            )
            #expect(Fields(entry) == Fields(opcode: 42, off: 0x2000, addr: 0x1000, len: 5, rw: bits, data: 2, addr3: 0x3000))
        }

        @Test func `reading an attribute carries the name and the value's room`() {
            var entry = Entry()
            unsafe entry.fgetxattr(target: .descriptor(3), name: pointer(0x1000), value: rawMutable(0x2000), length: 5, data: 1)
            #expect(Fields(entry) == Fields(opcode: 43, fd: 3, off: 0x2000, addr: 0x1000, len: 5, data: 1))

            unsafe entry.getxattr(
                name: pointer(0x1000),
                value: rawMutable(0x2000),
                path: pointer(0x3000),
                length: 5,
                data: 2
            )
            #expect(Fields(entry) == Fields(opcode: 44, off: 0x2000, addr: 0x1000, len: 5, data: 2, addr3: 0x3000))
        }
    }
#endif
