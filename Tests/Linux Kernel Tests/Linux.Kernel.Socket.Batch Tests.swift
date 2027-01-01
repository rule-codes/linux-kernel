#if os(Linux)

    import Cardinal
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import Linux_Kernel
    import Standard_Library_Extensions_Test_Support
    import Testing

    extension Linux.Kernel.Socket.Batch {
        @Suite(.hang) struct Test {}
    }

    extension Linux.Kernel.Socket.Batch.Test {
        typealias Socket = ISO.`9945`.Kernel.Socket
        typealias Batch = Linux.Kernel.Socket.Batch

        struct Link: ~Copyable {
            let sender: ISO.`9945`.Kernel.Descriptor
            let receiver: ISO.`9945`.Kernel.Descriptor
            let address: Socket.Address.Storage
            let length: Socket.Address.Length

            init() throws {
                let receiving = try Socket.Create.create(domain: .inet, kind: .datagram)
                try Socket.Bind.bind(receiving, address: Socket.Address.IPv4.loopback(port: 0))
                let local = try Socket.Name.local(receiving)
                let sending = try Socket.Create.create(domain: .inet, kind: .datagram)
                receiver = receiving
                sender = sending
                address = local.address
                length = local.length
            }
        }

        static func bytes(_ text: String) -> [Byte] {
            text.utf8.map { Byte($0) }
        }

        @Test func `two datagrams are sent and received in one call each`() throws {
            let link = try Link()
            var outgoing = try Batch(slots: 2, capacity: 64)
            try outgoing.append(Self.bytes("first").span, to: link.address, length: link.length)
            try outgoing.append(Self.bytes("second").span, to: link.address, length: link.length)
            let sent = try outgoing.send(on: link.sender)
            #expect(sent == 2)
            var incoming = try Batch(slots: 4, capacity: 4)
            let received = try incoming.receive(on: link.receiver, options: .waitForOne)
            #expect(received == 2)
            let length = try incoming.bytes(at: 0).count
            let first = try incoming.bytes(at: 0)[0]
            let second = try incoming.bytes(at: 1)[0]
            let truncated = try incoming.isTruncated(at: 0)
            let family = try incoming.address(at: 0).address.family
            let segment = try incoming.segment(at: 0)
            #expect(length == 4)
            #expect(first == Self.bytes("f")[0])
            #expect(second == Self.bytes("s")[0])
            #expect(truncated)
            #expect(family == .inet)
            #expect(segment == nil)
        }

        @Test func `a segmented datagram arrives as several`() throws {
            let link = try Link()
            var outgoing = try Batch(slots: 1, capacity: 16)
            try outgoing.append(Self.bytes("abcdefgh").span, to: link.address, length: link.length, segment: 4)
            let sent = try outgoing.send(on: link.sender)
            #expect(sent == 1)
            var incoming = try Batch(slots: 2, capacity: 16)
            let received = try incoming.receive(on: link.receiver)
            #expect(received == 2)
            let length = try incoming.bytes(at: 0).count
            let first = try incoming.bytes(at: 1)[0]
            #expect(length == 4)
            #expect(first == Self.bytes("e")[0])
        }

        @Test func `messages in the caller's memory are sent and received in one call each`() throws {
            typealias Header = Socket.Message.Header
            let link = try Link()
            try Socket.Connect.connect(link.sender, address: link.address, length: link.length)
            var outgoing: [UInt8] = [1, 2, 3]
            let sent = try outgoing.withUnsafeMutableBytes { bytes in
                var segments = unsafe [
                    ISO.`9945`.Kernel.IO.Vector.Segment(UnsafeMutableRawBufferPointer(rebasing: bytes[..<2])),
                    ISO.`9945`.Kernel.IO.Vector.Segment(UnsafeMutableRawBufferPointer(rebasing: bytes[2...])),
                ]
                return try segments.withUnsafeMutableBufferPointer { segments in
                    var messages = (0..<2).map { index in
                        var header = Header()
                        header.vectors = unsafe .init(pointer: segments.baseAddress! + index, count: 1)
                        return Batch.Message(header: header)
                    }
                    return try messages.withUnsafeMutableBufferPointer {
                        try unsafe Batch.send($0, on: link.sender)
                    }
                }
            }
            #expect(sent == 2)
            var incoming = [UInt8](repeating: 0, count: 8)
            var names = [Socket.Address.Storage(), Socket.Address.Storage()]
            let lengths = try incoming.withUnsafeMutableBytes { bytes in
                var segments = unsafe [
                    ISO.`9945`.Kernel.IO.Vector.Segment(UnsafeMutableRawBufferPointer(rebasing: bytes[..<4])),
                    ISO.`9945`.Kernel.IO.Vector.Segment(UnsafeMutableRawBufferPointer(rebasing: bytes[4...])),
                ]
                return try segments.withUnsafeMutableBufferPointer { segments in
                    try names.withUnsafeMutableBufferPointer { names in
                        var messages = (0..<2).map { index in
                            var header = Header()
                            header.name = unsafe .init(
                                pointer: UnsafeMutableRawPointer(names.baseAddress! + index),
                                length: Socket.Address.Storage.size
                            )
                            header.vectors = unsafe .init(pointer: segments.baseAddress! + index, count: 1)
                            return Batch.Message(header: header)
                        }
                        let count = try messages.withUnsafeMutableBufferPointer {
                            try unsafe Batch.receive($0, on: link.receiver, options: .waitForOne)
                        }
                        #expect(count == 2)
                        return messages.map(\.length)
                    }
                }
            }
            #expect(lengths == [2, 1])
            #expect(incoming == [1, 2, 0, 0, 3, 0, 0, 0])
            #expect(names.allSatisfy { $0.family == .inet })
        }

        @Test func `a batch refuses what does not fit`() throws {
            var batch = try Batch(slots: 1, capacity: 2)
            #expect(throws: Batch.Error.oversized) { try batch.append(Self.bytes("abc").span) }
            #expect(throws: Batch.Error.segment) { try batch.append(Self.bytes("a").span, segment: 0) }
            try batch.append(Self.bytes("a").span)
            #expect(throws: Batch.Error.full) { try batch.append(Self.bytes("a").span) }
            batch.removeAll()
            let count = batch.count
            #expect(count == 0)
        }

        @Test(
            arguments: [
                (1025, 0),
                (.max, 1),
                (1, .max),
                (3, UInt(Int.max / 2)),
            ] as [(UInt, UInt)]
        )
        func `a batch past one call or past memory is refused`(slots: UInt, capacity: UInt) {
            #expect(throws: Batch.Error.size) { _ = try Batch(slots: Cardinal(slots), capacity: Cardinal(capacity)) }
        }

        @Test func `a batch without slots holds nothing`() throws {
            var batch = try Batch(slots: 0, capacity: 8)
            #expect(throws: Batch.Error.full) { try batch.append(Self.bytes("a").span) }
            let link = try Link()
            #expect(try batch.receive(on: link.receiver) == 0)
        }

        @Test func `a datagram past the last one is refused`() throws {
            var batch = try Batch(slots: 2, capacity: 2)
            try batch.append(Self.bytes("a").span)
            #expect(try batch.bytes(at: 0).count == 1)
            #expect(try batch.address(at: 0).length == 0)
            #expect(try batch.isTruncated(at: 0) == false)
            #expect(try batch.segment(at: 0) == nil)
            #expect(throws: Batch.Error.index) { _ = try batch.bytes(at: 1).count }
            #expect(throws: Batch.Error.index) { _ = try batch.address(at: 1) }
            #expect(throws: Batch.Error.index) { _ = try batch.isTruncated(at: 1) }
            #expect(throws: Batch.Error.index) { _ = try batch.segment(at: .max) }
        }

        @Test func `an address longer than its storage is refused`() throws {
            let link = try Link()
            var batch = try Batch(slots: 2, capacity: 2)
            #expect(throws: Batch.Error.address) {
                try batch.append(Self.bytes("a").span, to: link.address, length: 129)
            }
            #expect(throws: Batch.Error.address) {
                try batch.append(Self.bytes("a").span, to: link.address, length: .init(UInt.max))
            }
            #expect(batch.count == 0)
            try batch.append(Self.bytes("a").span, to: link.address, length: 128)
            #expect(try batch.address(at: 0).length == 128)
        }

        @Test func `each datagram keeps the address it was appended with`() throws {
            var batch = try Batch(slots: 2, capacity: 1)
            for port in [1, 2] as [UInt16] {
                let address = Socket.Address.IPv4.loopback(port: .init(port)).storage
                try batch.append(Self.bytes("a").span, to: address, length: 16)
            }
            #expect(try batch.address(at: 0).address.ipv4?.port == 1)
            #expect(try batch.address(at: 1).address.ipv4?.port == 2)
        }

        @Test func `a segment is at least one byte and at most 65535`() throws {
            var batch = try Batch(slots: 2, capacity: 1)
            #expect(throws: Batch.Error.segment) { try batch.append(Self.bytes("a").span, segment: 65536) }
            #expect(throws: Batch.Error.segment) { try batch.append(Self.bytes("a").span, segment: .max) }
            try batch.append(Self.bytes("a").span, segment: 1)
            try batch.append(Self.bytes("a").span, segment: 65535)
            #expect(batch.count == 2)
        }

        @Test func `each datagram arrives whole with the address of its sender`() throws {
            let link = try Link()
            try Socket.Bind.bind(link.sender, address: Socket.Address.IPv4.loopback(port: 0))
            let sender = try Socket.Name.local(link.sender)
            var outgoing = try Batch(slots: 3, capacity: 8)
            for text in ["one", "", "eightful"] {
                try outgoing.append(Self.bytes(text).span, to: link.address, length: link.length)
            }
            #expect(try outgoing.send(on: link.sender) == 3)
            var incoming = try Batch(slots: 3, capacity: 8)
            #expect(try incoming.receive(on: link.receiver) == 3)
            for (index, text) in zip([0, 1, 2] as [Cardinal], ["one", "", "eightful"]) {
                let bytes = try incoming.bytes(at: index)
                var whole: [Byte] = []
                for position in bytes.indices { whole.append(bytes[position]) }
                #expect(whole == Self.bytes(text))
                let address = try incoming.address(at: index)
                #expect(address.length == sender.length)
                #expect(address.address.ipv4?.port == sender.address.ipv4?.port)
                #expect(try incoming.isTruncated(at: index) == false)
            }
        }

        @Test func `a batch sends on from the datagram it is told`() throws {
            let link = try Link()
            var outgoing = try Batch(slots: 3, capacity: 1)
            for text in ["a", "b", "c"] {
                try outgoing.append(Self.bytes(text).span, to: link.address, length: link.length)
            }
            #expect(try outgoing.send(on: link.sender, after: 3) == 0)
            #expect(try outgoing.send(on: link.sender, after: .max) == 0)
            #expect(try outgoing.send(on: link.sender, after: 1) == 2)
            var incoming = try Batch(slots: 3, capacity: 1)
            #expect(try incoming.receive(on: link.receiver, options: .waitForOne) == 2)
            #expect(try incoming.bytes(at: 0)[0] == Self.bytes("b")[0])
            #expect(try incoming.bytes(at: 1)[0] == Self.bytes("c")[0])
        }

        @Test func `a coalesced datagram tells the size of its segments`() throws {
            let link = try Link()
            try Socket.Option.set(link.receiver, level: .udp, name: .udpReceiveOffload, value: 1)
            var outgoing = try Batch(slots: 1, capacity: 16)
            try outgoing.append(Self.bytes("abcdefgh").span, to: link.address, length: link.length, segment: 4)
            #expect(try outgoing.send(on: link.sender) == 1)
            var incoming = try Batch(slots: 2, capacity: 16)
            #expect(try incoming.receive(on: link.receiver, options: .waitForOne) == 1)
            #expect(try incoming.bytes(at: 0).count == 8)
            #expect(try incoming.segment(at: 0) == 4)
        }

        @Test func `the kernel's refusal to send or receive is thrown`() throws {
            let link = try Link()
            var batch = try Batch(slots: 1, capacity: 1)
            try batch.append(Self.bytes("a").span)
            #expect(throws: Socket.Error(code: .posix(EDESTADDRREQ))) { try batch.send(on: link.sender) }
            #expect(throws: Socket.Error(code: .posix(EAGAIN))) {
                try batch.receive(on: link.sender, options: Socket.Message.Options(rawValue: 0x40))
            }
            #expect(batch.count == 0)
        }

        @Test func `a batch holds the 1024 datagrams that one call takes`() throws {
            var batch = try Batch(slots: 1024, capacity: 1)
            for _ in 0..<1024 { try batch.append(Self.bytes("a").span) }
            #expect(batch.count == 1024)
            #expect(throws: Batch.Error.full) { try batch.append(Self.bytes("a").span) }
        }

        @Test func `a batch with nothing left to send asks nothing of the kernel`() throws {
            let directory = try Directory()
            let file = try directory.open("file")
            var batch = try Batch(slots: 1, capacity: 1)
            try batch.append(Self.bytes("a").span)
            #expect(throws: Socket.Error(code: .posix(ENOTSOCK))) { try batch.send(on: file) }
            #expect(try batch.send(on: file, after: 1) == 0)
        }
    }

#endif
