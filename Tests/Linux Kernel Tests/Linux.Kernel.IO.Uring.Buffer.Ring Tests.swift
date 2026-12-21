#if os(Linux)
    import Testing
    @testable import Linux_Kernel

    import ISO_9945
    private typealias Kernel = Linux.Kernel

    #if canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #endif

    private func probeProvidedBufferRing() -> Bool {
        guard let count = Kernel.IO.Uring.Buffer.Ring.Count(1) else { return false }
        do throws(Kernel.IO.Uring.Error) {
            var params = Kernel.IO.Uring.Params()
            let descriptor = try Kernel.IO.Uring.setup(
                entries: Kernel.IO.Uring.Submission.Count(_unchecked: Cardinal.one),
                params: &params
            )
            let uring = try Kernel.IO.Uring(descriptor: descriptor, params: params)
            let ring = try Kernel.IO.Uring.Buffer.Ring(entries: count)
            try uring.register(ring, group: 0)
            try uring.unregister(group: 0)
            return true
        } catch {
            return false
        }
    }

    extension Kernel.IO.Uring.Buffer.Ring {
        enum Test {
            @Suite struct Unit {}
            @Suite(
                .enabled(
                    if: probeProvidedBufferRing(),
                    "the kernel lacks io_uring or IORING_REGISTER_PBUF_RING (Linux 5.19)"
                )
            )
            struct Integration {}
        }
    }

    extension Kernel.IO.Uring.Buffer.Ring.Test.Unit {
        @Test
        func `Count takes powers of two up to 32768`() {
            #expect(Kernel.IO.Uring.Buffer.Ring.Count(1)?.rawValue == 1)
            #expect(Kernel.IO.Uring.Buffer.Ring.Count(32768) == .maximum)
            #expect(Kernel.IO.Uring.Buffer.Ring.Count(0) == nil)
            #expect(Kernel.IO.Uring.Buffer.Ring.Count(12) == nil)
        }

        @Test
        func `Entry and Registration match the kernel's layout`() {
            #expect(MemoryLayout<Kernel.IO.Uring.Buffer.Ring.Entry>.stride == 16)
            #expect(MemoryLayout<Kernel.IO.Uring.Buffer.Ring.Registration>.size == 40)
        }

        @Test
        func `add writes the slot and advance publishes the tail`() throws {
            let count = try #require(Kernel.IO.Uring.Buffer.Ring.Count(4))
            var ring = try Kernel.IO.Uring.Buffer.Ring(entries: count)
            let storage = UnsafeMutableRawPointer.allocate(byteCount: 32, alignment: 16)
            defer { unsafe storage.deallocate() }

            unsafe ring.add(address: storage, length: .init(UInt32(32)), index: 3)
            #expect(unsafe ring.shared.pointee == 0)
            ring.advance()
            #expect(unsafe ring.shared.pointee == 1)

            let entry = unsafe ring.base.pointee
            #expect(entry.address == UInt64(UInt(bitPattern: storage)))
            #expect(entry.length.underlying == 32)
            #expect(entry.index == 3)

            let registration = ring.registration(group: 9, options: .incremental)
            #expect(registration.group == 9)
            #expect(registration.entries == count)
            #expect(registration.options == .incremental)
        }
    }

    extension Kernel.IO.Uring.Buffer.Ring.Test.Integration {
        @Test(.timeLimit(.minutes(1)))
        func `a read picks a buffer of the registered ring and names its id`() throws {
            var params = Kernel.IO.Uring.Params()
            let descriptor = try Kernel.IO.Uring.setup(
                entries: Kernel.IO.Uring.Submission.Count(_unchecked: Cardinal(4)),
                params: &params
            )
            var uring = try Kernel.IO.Uring(descriptor: consume descriptor, params: params)

            let group: Kernel.IO.Uring.Buffer.Group = 7
            let size = 64
            let count = try #require(Kernel.IO.Uring.Buffer.Ring.Count(4))
            var ring = try Kernel.IO.Uring.Buffer.Ring(entries: count)
            let storage = UnsafeMutableRawPointer.allocate(byteCount: size * 4, alignment: 16)
            defer { unsafe storage.deallocate() }

            for id in UInt16(10)..<14 {
                unsafe ring.add(
                    address: storage.advanced(by: Int(id - 10) * size),
                    length: .init(UInt32(size)),
                    index: Kernel.IO.Uring.Buffer.Index(id)
                )
            }
            ring.advance()
            try uring.register(ring, group: group)
            defer { try? uring.unregister(group: group) }

            var fds: [Int32] = [-1, -1]
            let created = unsafe pipe(&fds)
            try #require(created == 0)
            defer {
                close(fds[0])
                close(fds[1])
            }
            let message: [UInt8] = Array("hello".utf8)
            let written = unsafe write(fds[1], message, message.count)
            try #require(written == message.count)

            var entry = Kernel.IO.Uring.Submission.Queue.Entry()
            entry.opcode = .read.standard
            entry._fd = fds[0]
            entry.len = .init(UInt32(size))
            entry.offset = .zero
            entry._bufferGroup = group
            entry.flags.insert(.bufferSelect)
            entry.data = 0xB0F
            uring.next.entry = entry
            uring.advance()

            _ = try uring.enter(toSubmit: uring.flush(), minComplete: 1, flags: .getEvents)

            var result: Int32 = -1
            var picked: Kernel.IO.Uring.Buffer.Index?
            _ = uring.drain(limit: 4) { completion in
                result = completion.res
                picked = completion.buffer.index
            }

            #expect(result == Int32(message.count))
            let index = try #require(picked)
            #expect(index == 10)
            let received = unsafe Array(
                UnsafeRawBufferPointer(start: storage, count: message.count)
            )
            #expect(received == message)
        }
    }
#endif
