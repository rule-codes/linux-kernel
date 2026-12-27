#if os(Linux)
    import Testing

    import Error
    import Memory
    @testable import Linux_Kernel

    import ISO_9945
    private typealias Kernel = Linux.Kernel
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address

    import ISO_9945_C_Library

    #if canImport(Linux_Kernel_Shims)
        import Linux_Kernel_Shims
    #endif

    extension Kernel.IO.Uring.Submission.Queue.Entry {
        @Suite struct `Prepare Tests` {
            @Suite struct Unit {}
        }
    }

    extension Kernel.IO.Uring.Submission.Queue.Entry.`Prepare Tests`.Unit {
        @Test
        func `nop sets opcode and data`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 42
            entry.nop(data: data)
            #expect(entry.opcode == .nop)
            #expect(entry.data == data)
        }

        @Test
        func `read sets opcode, target, buffer addr, length, and offset`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 99
            let buf = unsafe UnsafeMutableRawPointer(bitPattern: 0x1000)!
            unsafe entry.read(
                target: .registered(7),
                buffer: buf,
                length: 4096,
                offset: 200,
                data: data
            )
            #expect(entry.opcode == .read.standard)
            #expect(entry.cValue.fd == 7)
            #expect(entry.flags.contains(.fixedFile))
            #expect(entry.addr == 0x1000)
            #expect(entry.len == 4096)
            #expect(entry.offset == 200)
            #expect(entry.data == data)
        }

        @Test
        func `write sets opcode, target, buffer addr, length, and offset`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 100
            let buf = unsafe UnsafeRawPointer(bitPattern: 0x2000)!
            unsafe entry.write(
                target: .registered(8),
                buffer: buf,
                length: 2048,
                offset: .zero,
                data: data
            )
            #expect(entry.opcode == .write.standard)
            #expect(entry.cValue.fd == 8)
            #expect(entry.addr == 0x2000)
            #expect(entry.len == 2048)
            #expect(entry.data == data)
        }

        @Test
        func `cancel sets opcode and target data`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let cancelTarget: Kernel.IO.Uring.Operation.Data = 0xBEEF
            let data: Kernel.IO.Uring.Operation.Data = 0xCAFE
            entry.cancel(target: cancelTarget, data: data)
            #expect(entry.opcode == .cancel.async)
            #expect(entry.addr == 0xBEEF)
            #expect(entry.data == data)
        }

        @Test
        func `fsync sets opcode and datasync flag`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 1
            entry.fsync(target: .registered(3), scope: .data, data: data)
            #expect(entry.opcode == .sync.file.standard)
            #expect(entry.cValue.fd == 3)
            #expect(entry.opFlags == 1)
            #expect(entry.data == data)
        }

        @Test
        func `close sets opcode and target`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 5
            entry.close(target: .registered(10), data: data)
            #expect(entry.opcode == .close)
            #expect(entry.cValue.fd == 10)
            #expect(entry.data == data)
        }
    }

    extension Kernel.IO.Uring.Submission.Queue.Entry.`Prepare Tests`.Unit {
        @Test
        func `read fixed sets opcode and buffer index`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 20
            let buf = unsafe UnsafeMutableRawPointer(bitPattern: 0x2000)!
            unsafe entry.read(
                target: .registered(8),
                buffer: buf,
                length: 1024,
                offset: .zero,
                bufferIndex: 3,
                data: data
            )
            #expect(entry.opcode == .read.fixed)
            #expect(entry.addr == 0x2000)
            #expect(entry.len == 1024)
            #expect(entry.cValue.buf_index == 3)
            #expect(entry.data == data)
        }

        @Test
        func `accept is single unless multishot is asked for`() {
            var single = Kernel.IO.Uring.Submission.Queue.Entry()
            unsafe single.accept(target: .registered(4), addr: nil, length: nil, data: 31, flags: [])
            #expect(single.opcode == .socket.accept)
            #expect(single.cValue.ioprio == 0)

            var multishot = Kernel.IO.Uring.Submission.Queue.Entry()
            unsafe multishot.accept(
                target: .registered(4),
                addr: nil,
                length: nil,
                delivery: .multishot,
                data: 32,
                flags: []
            )
            #expect(multishot.opcode == .socket.accept)
            #expect(multishot.cValue.ioprio == 1)
            #expect(multishot.data == 32)
        }

        @Test
        func `recv from a buffer group sets the group, buffer select, and multishot when asked for`() {
            var single = Kernel.IO.Uring.Submission.Queue.Entry()
            single.recv(target: .registered(5), length: 512, bufferGroup: 9, data: 33, flags: [])
            #expect(single.opcode == .socket.receive)
            #expect(single.cValue.buf_group == 9)
            #expect(single.flags.contains(.bufferSelect))
            #expect(single.len == 512)
            #expect(single.addr == 0)
            #expect(single.cValue.ioprio == 0)

            var multishot = Kernel.IO.Uring.Submission.Queue.Entry()
            multishot.recv(
                target: .registered(5),
                length: 0,
                bufferGroup: 9,
                delivery: .multishot,
                data: 34,
                flags: []
            )
            #expect(multishot.opcode == .socket.receive)
            #expect(multishot.cValue.buf_group == 9)
            #expect(multishot.flags.contains(.bufferSelect))
            #expect(multishot.cValue.ioprio == 2)
            #expect(multishot.data == 34)
        }

        @Test
        func `read multishot sets opcode, buffer group, and buffer select flag`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 30
            entry.read(
                target: .registered(2),
                length: 8192,
                offset: .current,
                bufferGroup: 7,
                data: data
            )
            #expect(entry.opcode == .read.multishot)
            #expect(entry.cValue.buf_group == 7)
            #expect(entry.flags.contains(.bufferSelect))
            #expect(entry.len == 8192)
            #expect(entry.data == data)
        }
    }

    extension Kernel.IO.Uring.Submission.Queue.Entry.`Prepare Tests`.Unit {
        @Test
        func `ftruncate sets opcode and length in offset field`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 40
            entry.ftruncate(target: .registered(11), length: 65536, data: data)
            #expect(entry.opcode == .file.ftruncate)
            #expect(entry.offset == 65536)
            #expect(entry.data == data)
        }
    }

    extension Kernel.IO.Uring.Submission.Queue.Entry.`Prepare Tests`.Unit {
        @Test
        func `unlinkat sets opcode, path, and flags`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 52
            let path = unsafe UnsafePointer<CChar>(bitPattern: 0x7000)!
            unsafe entry.unlinkat(
                target: .registered(2),
                path: path,
                data: data,
                flags: ISO.`9945`.Kernel.File.At.Options(rawValue: Int32(bitPattern: UInt32(0x200)))
            )
            #expect(entry.opcode == .file.unlinkat)
            #expect(entry.addr == 0x7000)
            #expect(entry.cValue.rw_flags == 0x200)
            #expect(entry.data == data)
        }

        @Test
        func `mkdirat sets opcode, path, and mode`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 53
            let path = unsafe UnsafePointer<CChar>(bitPattern: 0x8000)!
            unsafe entry.mkdirat(target: .registered(3), path: path, mode: 0o755, data: data)
            #expect(entry.opcode == .file.mkdirat)
            #expect(entry.addr == 0x8000)
            #expect(entry.cValue.len == 0o755)
            #expect(entry.data == data)
        }
    }

    extension Kernel.IO.Uring.Submission.Queue.Entry.`Prepare Tests`.Unit {
        @Test
        func `socket sets domain in fd, protocol in len, kind in off`() {
            typealias SocketProtocol = Kernel.Socket.`Protocol`
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 60
            entry.socket(
                domain: ISO.`9945`.Kernel.Socket.Address.Family(rawValue: 2),
                kind: ISO.`9945`.Kernel.Socket.Kind(rawValue: 1),
                protocol: SocketProtocol(rawValue: 6),
                data: data,
                flags: ISO.`9945`.Kernel.Socket.Options(rawValue: 0)
            )
            #expect(entry.opcode == .socket.create)
            #expect(entry.cValue.fd == 2)
            #expect(entry.cValue.len == UInt32(bitPattern: 6))
            #expect(entry.cValue.off == 1)
            #expect(entry.data == data)
        }

        @Test
        func `listen sets opcode and backlog`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 62
            entry.listen(target: .registered(13), backlog: 128, data: data)
            #expect(entry.opcode == .socket.listen)
            #expect(entry.cValue.off == 128)
            #expect(entry.data == data)
        }

        @Test
        func `shutdown sets opcode and mode`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 63
            entry.shutdown(
                target: .registered(14),
                how: Kernel.Socket.Shutdown.Mode(rawValue: 2),
                data: data
            )
            #expect(entry.opcode == .socket.shutdown)
            #expect(entry.cValue.len == UInt32(bitPattern: 2))
            #expect(entry.data == data)
        }
    }

    extension Kernel.IO.Uring.Submission.Queue.Entry.`Prepare Tests`.Unit {
        @Test
        func `timeout remove sets opcode, target data, and fd to -1`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let target: Kernel.IO.Uring.Operation.Data = 0xAAAA
            let data: Kernel.IO.Uring.Operation.Data = 70
            entry.timeout(remove: target, data: data)
            #expect(entry.opcode == .timeout.remove)
            #expect(entry.cValue.fd == -1)
            #expect(entry.addr == 0xAAAA)
            #expect(entry.data == data)
        }

        @Test
        func `timeout sets one time in the length and its completion count in the offset`() {
            var after = Kernel.IO.Uring.Submission.Queue.Entry()
            var deadline = Kernel.IO.Uring.Submission.Queue.Entry()
            var time = Kernel.Time.Specification(seconds: 1, nanoseconds: 0)
            withUnsafePointer(to: &time) { pointer in
                unsafe after.timeout(after: pointer, count: 3, data: 74)
                unsafe deadline.timeout(deadline: pointer, count: 3, clock: .boottime, data: 75)
            }
            #expect(after.opcode == .timeout.standard)
            #expect(after.cValue.len == 1)
            #expect(after.cValue.off == 3)
            #expect(after.cValue.rw_flags == 0)
            #expect(deadline.opcode == .timeout.standard)
            #expect(deadline.cValue.len == 1)
            #expect(deadline.cValue.off == 3)
            #expect(deadline.cValue.rw_flags == IORING_TIMEOUT_ABS | IORING_TIMEOUT_BOOTTIME)
        }

        @Test
        func `a timeout that repeats sets the multishot flag, beside the absolute flag of a deadline`() {
            var after = Kernel.IO.Uring.Submission.Queue.Entry()
            var deadline = Kernel.IO.Uring.Submission.Queue.Entry()
            var time = Kernel.Time.Specification(seconds: 1, nanoseconds: 0)
            withUnsafePointer(to: &time) { pointer in
                unsafe after.timeout(after: pointer, delivery: .multishot, data: 76)
                unsafe deadline.timeout(deadline: pointer, delivery: .multishot, data: 77)
            }
            #expect(after.cValue.rw_flags == 1 << 6)
            #expect(deadline.cValue.rw_flags == 1 << 6 | IORING_TIMEOUT_ABS)
        }

        @Test
        func `more vectors than 32 bits count are as many as 32 bits hold, which the kernel refuses`() {
            let segment = unsafe ISO.`9945`.Kernel.IO.Vector.Segment(base: nil, length: .zero)
            withUnsafePointer(to: segment) { pointer in
                let vectors = unsafe UnsafeBufferPointer(start: pointer, count: Int(UInt32.max) + 1)
                var entry = Kernel.IO.Uring.Submission.Queue.Entry()
                unsafe entry.read(target: .none, vectors: vectors, offset: .zero, data: 1)
                #expect(entry.cValue.len == .max)
                unsafe entry.write(target: .none, vectors: vectors, offset: .zero, data: 1)
                #expect(entry.cValue.len == .max)
                unsafe entry.read(target: .none, vectors: vectors, offset: .zero, bufferIndex: 0, data: 1)
                #expect(entry.cValue.len == .max)
                unsafe entry.write(target: .none, vectors: vectors, offset: .zero, bufferIndex: 0, data: 1)
                #expect(entry.cValue.len == .max)
            }
        }

        @Test
        func `timeout update to a deadline sets opcode, target data, the time's address and the absolute flag, and no clock`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            var time = Kernel.Time.Specification(seconds: 5, nanoseconds: 7)
            let target: Kernel.IO.Uring.Operation.Data = 0xAAAA
            let data: Kernel.IO.Uring.Operation.Data = 71
            withUnsafePointer(to: &time) { pointer in
                unsafe entry.timeout(update: target, deadline: pointer, data: data)
                #expect(entry.cValue.off == UInt64(UInt(bitPattern: pointer)))
            }
            #expect(entry.opcode == .timeout.remove)
            #expect(entry.cValue.fd == -1)
            #expect(entry.addr == 0xAAAA)
            #expect(entry.cValue.rw_flags == IORING_TIMEOUT_UPDATE | IORING_TIMEOUT_ABS)
            #expect(entry.data == data)
        }

        @Test
        func `timeout update to a duration sets the update flag without the absolute flag`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            var time = Kernel.Time.Specification(seconds: 1, nanoseconds: 0)
            let target: Kernel.IO.Uring.Operation.Data = 0xAAAA
            let data: Kernel.IO.Uring.Operation.Data = 73
            withUnsafePointer(to: &time) { pointer in
                unsafe entry.timeout(update: target, after: pointer, data: data)
                #expect(entry.cValue.off == UInt64(UInt(bitPattern: pointer)))
            }
            #expect(entry.opcode == .timeout.remove)
            #expect(entry.addr == 0xAAAA)
            #expect(entry.cValue.rw_flags == IORING_TIMEOUT_UPDATE)
            #expect(entry.data == data)
        }

        @Test
        func `poll remove sets opcode and target data`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let target: Kernel.IO.Uring.Operation.Data = 0xBBBB
            let data: Kernel.IO.Uring.Operation.Data = 72
            entry.poll(remove: target, data: data)
            #expect(entry.opcode == .poll.remove)
            #expect(entry.cValue.fd == -1)
            #expect(entry.addr == 0xBBBB)
            #expect(entry.data == data)
        }
    }

    extension Kernel.IO.Uring.Submission.Queue.Entry.`Prepare Tests`.Unit {
        @Test
        func `message ring sets opcode, target ring fd, value, and target data`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let targetData: Kernel.IO.Uring.Operation.Data = 0xF00D
            let data: Kernel.IO.Uring.Operation.Data = 80
            entry.message(
                ring: 5,
                value: 42,
                targetData: targetData,
                data: data,
                flags: Kernel.IO.Uring.Message.Options(rawValue: 0)
            )
            #expect(entry.opcode == .ring.msg)
            #expect(entry.cValue.fd == 5)
            #expect(entry.cValue.len == 42)
            #expect(entry.cValue.off == 0xF00D)
            #expect(entry.data == data)
        }

        @Test
        func `provide buffers sets opcode, fd as count, buffer group, and start id`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 81
            let buf = unsafe UnsafeRawPointer(bitPattern: 0xD000)!
            unsafe entry.provide(
                buffer: buf,
                length: 4096,
                count: 16,
                group: 3,
                startId: 100,
                data: data
            )
            #expect(entry.opcode == .buffer.provide)
            #expect(entry.cValue.fd == 16)
            #expect(entry.addr == 0xD000)
            #expect(entry.len == 4096)
            #expect(entry.cValue.off == 100)
            #expect(entry.cValue.buf_group == 3)
            #expect(entry.data == data)
        }

        @Test
        func `remove buffers sets opcode, fd as count, and buffer group`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 82
            entry.remove(bufferCount: 8, group: 5, data: data)
            #expect(entry.opcode == .buffer.remove)
            #expect(entry.cValue.fd == 8)
            #expect(entry.cValue.buf_group == 5)
            #expect(entry.data == data)
        }

        @Test
        func `uring command sets opcode and cmd op`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 83
            entry.command(target: .registered(25), op: 0x7F, data: data)
            #expect(entry.opcode == .ring.cmd)

            #expect(entry.commandOpcode == 0x7F)
            #expect(entry.data == data)
        }

        @Test
        func `install fd sets opcode and flags`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 84
            entry.install(
                fd: 10,
                data: data,
                flags: Kernel.IO.Uring.Fixed.Install.Options(rawValue: 0x01)
            )
            #expect(entry.opcode == .fixed.install)
            #expect(entry.cValue.fd == 10)
            #expect(entry.cValue.rw_flags == 0x01)
            #expect(entry.data == data)
        }

        @Test
        func `pipe sets opcode and fd to -1`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 85
            let fds = unsafe UnsafeMutablePointer<Int32>(bitPattern: 0xE000)!
            unsafe entry.pipe(
                fds: fds,
                data: data,
                flags: Kernel.Pipe.Options(rawValue: Int32(bitPattern: UInt32(0x80000)))
            )
            #expect(entry.opcode == .pipe.create)
            #expect(entry.cValue.fd == -1)
            #expect(entry.addr == 0xE000)
            #expect(entry.cValue.rw_flags == 0x80000)
            #expect(entry.data == data)
        }

        @Test
        func `nop128 sets opcode`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 86
            entry.nop128(data: data)
            #expect(entry.opcode == .nop128)
            #expect(entry.data == data)
        }

        @Test
        func `files update sets opcode, fds addr, count, and offset`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 88
            let fds = unsafe UnsafePointer<Int32>(bitPattern: 0x1100)!
            unsafe entry.files(update: fds, count: 4, offset: 10, data: data)
            #expect(entry.opcode == .file.update)
            #expect(entry.cValue.fd == -1)
            #expect(entry.addr == 0x1100)
            #expect(entry.cValue.len == 4)
            #expect(entry.cValue.off == 10)
            #expect(entry.data == data)
        }
    }

    extension Kernel.IO.Uring.Submission.Queue.Entry.`Prepare Tests`.Unit {
        @Test
        func `fadvise sets opcode, offset, length, and advice`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 90
            entry.fadvise(
                target: .registered(30),
                offset: .zero,
                length: 0,
                advice: ISO.`9945`.Kernel.File.Advice(rawValue: 2),
                data: data
            )
            #expect(entry.opcode == .file.fadvise)
            #expect(entry.cValue.rw_flags == 2)
            #expect(entry.data == data)
        }

        @Test
        func `madvise sets opcode, addr, length, advice, and fd to -1`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            let data: Kernel.IO.Uring.Operation.Data = 91
            let addr = unsafe UnsafeMutableRawPointer(bitPattern: 0x10000)!
            unsafe entry.madvise(
                addr: addr,
                length: 4096,
                advice: Memory.Map.Advice(rawValue: 4),
                data: data
            )
            #expect(entry.opcode == .memory.madvise)
            #expect(entry.cValue.fd == -1)
            #expect(entry.addr == 0x10000)
            #expect(entry.len == 4096)
            #expect(entry.cValue.rw_flags == 4)
            #expect(entry.data == data)
        }
    }

    extension Kernel.IO.Uring.Submission.Queue.Entry.`Prepare Tests`.Unit {
        @Test
        func `mutating methods zero-initialize before setting fields`() {
            var entry = Kernel.IO.Uring.Submission.Queue.Entry()

            let buf = unsafe UnsafeMutableRawPointer(bitPattern: 0x5000)!
            unsafe entry.read(
                target: .registered(99),
                buffer: buf,
                length: 4096,
                offset: 1000,
                data: 1
            )
            #expect(entry.cValue.fd == 99)
            #expect(entry.addr == 0x5000)

            entry.nop(data: 2)
            #expect(entry.opcode == .nop)
            #expect(entry.data == 2)
            #expect(entry.cValue.fd == 0)
            #expect(entry.addr == 0)
            #expect(entry.cValue.len == 0)
            #expect(entry.cValue.off == 0)
        }
    }

#endif
