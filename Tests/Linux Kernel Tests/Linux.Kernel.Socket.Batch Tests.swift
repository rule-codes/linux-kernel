#if os(Linux)

    import Cardinal
    import ISO_9945
    import ISO_9945_Kernel_Socket
    import Linux_Kernel
    import Testing

    extension Linux.Kernel.Socket.Batch {
        @Suite(.timeLimit(.minutes(1))) struct Test {}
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
            var outgoing = Batch(slots: 2, capacity: 64)
            try outgoing.append(Self.bytes("first").span, to: link.address, length: link.length)
            try outgoing.append(Self.bytes("second").span, to: link.address, length: link.length)
            let sent = try outgoing.send(on: link.sender)
            #expect(sent == 2)
            var incoming = Batch(slots: 4, capacity: 4)
            let received = try incoming.receive(on: link.receiver, options: .waitForOne)
            #expect(received == 2)
            let length = incoming.bytes(at: 0).count
            let first = incoming.bytes(at: 0)[0]
            let second = incoming.bytes(at: 1)[0]
            let truncated = incoming.isTruncated(at: 0)
            let family = incoming.address(at: 0).address.family
            let segment = incoming.segment(at: 0)
            #expect(length == 4)
            #expect(first == Self.bytes("f")[0])
            #expect(second == Self.bytes("s")[0])
            #expect(truncated)
            #expect(family == .inet)
            #expect(segment == nil)
        }

        @Test func `a segmented datagram arrives as several`() throws {
            let link = try Link()
            var outgoing = Batch(slots: 1, capacity: 16)
            try outgoing.append(Self.bytes("abcdefgh").span, to: link.address, length: link.length, segment: 4)
            let sent = try outgoing.send(on: link.sender)
            #expect(sent == 1)
            var incoming = Batch(slots: 2, capacity: 16)
            let received = try incoming.receive(on: link.receiver)
            #expect(received == 2)
            let length = incoming.bytes(at: 0).count
            let first = incoming.bytes(at: 1)[0]
            #expect(length == 4)
            #expect(first == Self.bytes("e")[0])
        }

        @Test func `a batch refuses what does not fit`() throws {
            var batch = Batch(slots: 1, capacity: 2)
            #expect(throws: Batch.Error.oversized) { try batch.append(Self.bytes("abc").span) }
            #expect(throws: Batch.Error.segment) { try batch.append(Self.bytes("a").span, segment: 0) }
            try batch.append(Self.bytes("a").span)
            #expect(throws: Batch.Error.full) { try batch.append(Self.bytes("a").span) }
            batch.removeAll()
            let count = batch.count
            #expect(count == 0)
        }
    }

#endif
