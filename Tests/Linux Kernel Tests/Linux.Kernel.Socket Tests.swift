#if os(Linux)

    import ISO_9945
    import ISO_9945_Kernel_Socket
    import Linux_Kernel
    import Testing

    @Suite struct `Linux.Kernel.Socket Tests` {
        typealias Socket = ISO.`9945`.Kernel.Socket

        @Test func `the protocols have their assigned numbers`() {
            typealias Number = Linux.Kernel.Socket.`Protocol`
            let protocols: [Number] = [.auto, .tcp, .udp, .raw, .sctp]
            #expect(protocols.map(\.rawValue) == [0, 6, 17, 255, 132])
        }

        @Test func `the ways to shut down have the kernel's numbers`() {
            typealias Mode = Linux.Kernel.Socket.Shutdown.Mode
            let modes: [Mode] = [.read, .write, .both]
            #expect(modes.map(\.rawValue) == [0, 1, 2])
        }

        @Test func `the message options have the kernel's bits`() {
            let options: [Socket.Message.Options] = [.more, .confirm, .waitForOne]
            #expect(options.map { Int32($0) } == [0x8000, 0x800, 0x10000])
        }

        @Test func `the options of a UDP socket are read back as set`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .datagram)
            try Socket.Option.set(socket, level: .udp, name: .udpSegment, value: 1200)
            #expect(try Socket.Option.get(socket, level: .udp, name: .udpSegment) as Int32 == 1200)
            try Socket.Option.set(socket, level: .socket, name: .reusePort, value: 1)
            #expect(try Socket.Option.get(socket, level: .socket, name: .reusePort) as Int32 == 1)
            #expect(try Socket.Option.get(socket, level: .socket, name: .domain) as Int32 == 2)
        }
    }

#endif
