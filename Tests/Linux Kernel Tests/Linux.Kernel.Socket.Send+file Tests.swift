#if os(Linux)

    import Error
    @_spi(Syscall) import ISO_9945
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Socket
    import Linux_Kernel
    import Standard_Library_Extensions_Test_Support
    import Testing

    extension Linux.Kernel.Socket.Send {
        @Suite(.hang) struct Test {}
    }

    extension Linux.Kernel.Socket.Send.Test {
        @Test func `a part of a file arrives on the socket`() throws {
            let directory = try Directory()
            try directory.write("hello world", to: "file")
            let file = try directory.open("file", O_RDONLY)
            let pair = try ISO.`9945`.Kernel.Socket.Pair.create()
            var offset = ISO.`9945`.Kernel.File.Offset(6)

            let sent = try Linux.Kernel.Socket.Send.file(file, offset: &offset, count: 64, to: pair.first)

            #expect(sent == 5)
            #expect(offset == ISO.`9945`.Kernel.File.Offset(11))
            var bytes = [UInt8](repeating: 0, count: 16)
            let received = unsafe recv(pair.second._rawValue, &bytes, bytes.count, Int32(MSG_DONTWAIT))
            try #require(received == 5)
            #expect(String(decoding: bytes[..<5], as: UTF8.self) == "world")
        }

        @Test func `an offset before the file is refused and stays`() throws {
            let directory = try Directory()
            try directory.write("hello", to: "file")
            let file = try directory.open("file", O_RDONLY)
            let pair = try ISO.`9945`.Kernel.Socket.Pair.create()
            var offset = ISO.`9945`.Kernel.File.Offset(-1)

            #expect(throws: ISO.`9945`.Kernel.Socket.Error(code: .posix(EINVAL))) {
                try Linux.Kernel.Socket.Send.file(file, offset: &offset, count: 1, to: pair.first)
            }
            #expect(offset == ISO.`9945`.Kernel.File.Offset(-1))
            offset = ISO.`9945`.Kernel.File.Offset(0)
            #expect(throws: ISO.`9945`.Kernel.Socket.Error(code: .posix(EINVAL))) {
                try Linux.Kernel.Socket.Send.file(file, offset: &offset, count: -1, to: pair.first)
            }
        }
    }

#endif
