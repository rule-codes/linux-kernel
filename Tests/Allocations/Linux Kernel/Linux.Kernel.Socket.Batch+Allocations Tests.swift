#if os(Linux) && !DEBUG
    import Benchmark
    import ISO_9945
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Linux_Kernel
    import Testing

    extension Allocations {

        // CEILING: A batch owns three blocks of memory: the headers, the datagrams and the bytes.
        @Test
        func `Linux.Kernel.Socket.Batch.init(slots:capacity:) allocates its three blocks`() {
            Self.record("Linux.Kernel.Socket.Batch.init(slots:capacity:)", expected: 3) {
                do throws(Linux.Kernel.Socket.Batch.Error) {
                    let batch = try Linux.Kernel.Socket.Batch(slots: 4, capacity: 16)
                    Benchmark.consume(batch.count)
                } catch {}
            }
        }

        @Test
        func `Linux.Kernel.Socket.Batch.append(_:segment:) writes into the batch`() throws {
            let bytes = [UInt8](1...3).map { Byte($0) }
            var batch = try Linux.Kernel.Socket.Batch(slots: 1, capacity: 16)
            Self.record("Linux.Kernel.Socket.Batch.append(_:segment:)", expected: 0) {
                batch.removeAll()
                do throws(Linux.Kernel.Socket.Batch.Error) { try batch.append(bytes.span, segment: 2) } catch {}
            }
        }

        @Test
        func `Linux.Kernel.Socket.Batch.append(_:to:length:segment:) writes into the batch`() throws {
            let bytes = [UInt8](1...3).map { Byte($0) }
            let address = ISO.`9945`.Kernel.Socket.Address.IPv4.loopback(port: 1).storage
            var batch = try Linux.Kernel.Socket.Batch(slots: 1, capacity: 16)
            Self.record("Linux.Kernel.Socket.Batch.append(_:to:length:segment:)", expected: 0) {
                batch.removeAll()
                do throws(Linux.Kernel.Socket.Batch.Error) {
                    try batch.append(bytes.span, to: address, length: 16)
                } catch {}
            }
        }

        @Test
        func `Linux.Kernel.Socket.Batch.bytes(at:) reads in place`() throws {
            let bytes = [UInt8](1...3).map { Byte($0) }
            var batch = try Linux.Kernel.Socket.Batch(slots: 1, capacity: 16)
            try batch.append(bytes.span)
            Self.record("Linux.Kernel.Socket.Batch.bytes(at:)", expected: 0) {
                do throws(Linux.Kernel.Socket.Batch.Error) { Benchmark.consume(try batch.bytes(at: 0).count) } catch {}
            }
        }

        @Test
        func `Linux.Kernel.Socket.Batch.address(at:) copies no memory of its own`() throws {
            let bytes = [UInt8](1...3).map { Byte($0) }
            var batch = try Linux.Kernel.Socket.Batch(slots: 1, capacity: 16)
            try batch.append(bytes.span)
            Self.record("Linux.Kernel.Socket.Batch.address(at:)", expected: 0) {
                do throws(Linux.Kernel.Socket.Batch.Error) { Benchmark.consume(try batch.address(at: 0)) } catch {}
            }
        }
    }
#endif
