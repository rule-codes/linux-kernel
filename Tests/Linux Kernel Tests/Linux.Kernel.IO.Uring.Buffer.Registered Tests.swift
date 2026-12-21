#if os(Linux)
    import Testing
    @testable import Linux_Kernel

    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_File
    private typealias Kernel = Linux.Kernel

    #if canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #endif

    extension Kernel.IO.Uring.Register.Buffers {
        enum Test {
            @Suite(.enabled(if: Kernel.IO.Uring.isSupported, "the kernel lacks io_uring"))
            struct Integration {}
        }
    }

    extension Kernel.IO.Uring.Register.Buffers.Test.Integration {

        private static let size = 4096

        private static func ring() throws(Kernel.IO.Uring.Error) -> Kernel.IO.Uring {
            var params = Kernel.IO.Uring.Params()
            let descriptor = try Kernel.IO.Uring.setup(
                entries: Kernel.IO.Uring.Submission.Count(_unchecked: Cardinal(4)),
                params: &params
            )
            return try Kernel.IO.Uring(descriptor: consume descriptor, params: params)
        }

        private static func register(
            _ storage: UnsafeMutableRawPointer,
            count: Int,
            on uring: borrowing Kernel.IO.Uring
        ) throws(Kernel.IO.Uring.Error) {
            let segments = unsafe (0..<count).map { index in
                unsafe ISO.`9945`.Kernel.IO.Vector.Segment(
                    base: storage.advanced(by: index * size),
                    length: Cardinal(UInt(size))
                )
            }
            try segments.withUnsafeBufferPointer { pointer throws(Kernel.IO.Uring.Error) in
                try unsafe uring.register(buffers: pointer)
            }
        }

        private static func result(of uring: inout Kernel.IO.Uring) throws(Kernel.IO.Uring.Error) -> Int32 {
            _ = try uring.enter(toSubmit: uring.flush(), minComplete: 1, flags: .getEvents)
            var result: Int32 = .min
            _ = uring.drain(limit: 4) { completion in result = completion.res }
            return result
        }

        @Test(.timeLimit(.minutes(1)))
        func `a pipe is written and read through registered buffers`() throws {
            var uring = try Self.ring()
            let storage = UnsafeMutableRawPointer.allocate(byteCount: Self.size * 2, alignment: Self.size)
            defer { unsafe storage.deallocate() }
            try unsafe Self.register(storage, count: 2, on: uring)

            var fds: [Int32] = [-1, -1]
            let created = unsafe pipe(&fds)
            try #require(created == 0)
            let reader = ISO.`9945`.Kernel.Descriptor(_rawValue: fds[0])
            let writer = ISO.`9945`.Kernel.Descriptor(_rawValue: fds[1])

            let message: [UInt8] = Array("hello".utf8)
            unsafe storage.copyMemory(from: message, byteCount: message.count)

            var write = Kernel.IO.Uring.Submission.Queue.Entry()
            unsafe write.write(
                target: .init(descriptor: writer),
                buffer: UnsafeRawPointer(storage),
                length: .init(UInt32(message.count)),
                offset: .zero,
                bufferIndex: 0,
                data: 1
            )
            uring.next.entry = write
            uring.advance()
            #expect(try Self.result(of: &uring) == Int32(message.count))

            let second = unsafe storage.advanced(by: Self.size)
            var read = Kernel.IO.Uring.Submission.Queue.Entry()
            unsafe read.read(
                target: .init(descriptor: reader),
                buffer: second,
                length: .init(UInt32(Self.size)),
                offset: .zero,
                bufferIndex: 1,
                data: 2
            )
            uring.next.entry = read
            uring.advance()
            #expect(try Self.result(of: &uring) == Int32(message.count))

            let received = unsafe Array(UnsafeRawBufferPointer(start: second, count: message.count))
            #expect(received == message)

            try uring.unregisterBuffers()
        }

        @Test(.timeLimit(.minutes(1)))
        func `a buffer index that is not registered fails with EFAULT`() throws {
            var uring = try Self.ring()
            let storage = UnsafeMutableRawPointer.allocate(byteCount: Self.size, alignment: Self.size)
            defer { unsafe storage.deallocate() }
            try unsafe Self.register(storage, count: 1, on: uring)

            var fds: [Int32] = [-1, -1]
            let created = unsafe pipe(&fds)
            try #require(created == 0)
            let reader = ISO.`9945`.Kernel.Descriptor(_rawValue: fds[0])
            _ = ISO.`9945`.Kernel.Descriptor(_rawValue: fds[1])

            var read = Kernel.IO.Uring.Submission.Queue.Entry()
            unsafe read.read(
                target: .init(descriptor: reader),
                buffer: storage,
                length: .init(UInt32(Self.size)),
                offset: .zero,
                bufferIndex: 5,
                data: 3
            )
            uring.next.entry = read
            uring.advance()
            #expect(try Self.result(of: &uring) == -EFAULT)
        }

        @Test
        func `a ring holds one registration at a time`() throws {
            let uring = try Self.ring()
            let storage = UnsafeMutableRawPointer.allocate(byteCount: Self.size, alignment: Self.size)
            defer { unsafe storage.deallocate() }

            #expect(throws: Kernel.IO.Uring.Error.register(.posix(ENXIO))) {
                try uring.unregisterBuffers()
            }
            try unsafe Self.register(storage, count: 1, on: uring)
            #expect(throws: Kernel.IO.Uring.Error.register(.posix(EBUSY))) {
                try unsafe Self.register(storage, count: 1, on: uring)
            }
            try uring.unregisterBuffers()
            try unsafe Self.register(storage, count: 1, on: uring)
        }
    }
#endif
