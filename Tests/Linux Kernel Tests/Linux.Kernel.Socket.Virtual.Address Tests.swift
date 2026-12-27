#if os(Linux)

    import ISO_9945
    import ISO_9945_Kernel_Socket
    import Linux_Kernel
    import Testing

    extension Linux.Kernel.Socket.Virtual.Address {
        @Suite struct Test {}
    }

    extension Linux.Kernel.Socket.Virtual.Address.Test {
        typealias Address = Linux.Kernel.Socket.Virtual.Address

        @Test func `an address is read back from its storage`() {
            let address = Address(context: .host, port: .init(rawValue: 1234))
            #expect(address.storage.family == .virtual)
            #expect(Address(address.storage) == address)
        }

        @Test func `its size is that of the kernel's 16 byte address`() {
            #expect(Address.size == .init(UInt(16)))
        }

        @Test func `the storage of another family is no address`() {
            #expect(Address(ISO.`9945`.Kernel.Socket.Address.IPv4.loopback(port: 1).storage) == nil)
        }

        @Test func `the kernel's reserved contexts and port have their numbers`() {
            typealias Virtual = Linux.Kernel.Socket.Virtual
            let contexts: [Virtual.Context] = [.any, .hypervisor, .local, .host]
            #expect(contexts.map { UInt32($0) } == [0xFFFF_FFFF, 0, 1, 2])
            #expect(UInt32(Virtual.Port.any) == 0xFFFF_FFFF)
        }
    }

#endif
