#if os(Linux)
    import ISO_9945
    import ISO_9945_Kernel_File
    import Linux_Kernel
    import Path
    import Testing

    @Suite struct `Linux.Kernel.File.Statx Tests` {}

    extension `Linux.Kernel.File.Statx Tests` {
        @Test func `an ordinary file is read and is not immutable`() throws {
            let directory = try Directory()
            try directory.write("abc", to: "file")

            let path = try Path(validating: "\(directory.path)/file")

            let metadata = try Linux.Kernel.File.Statx.get(path: path.view)

            #expect(metadata.size == 3)
            #expect(!metadata.attributes.contains(.immutable))
        }

        @Test func `a descriptor is read as the file it was opened at`() throws {
            let directory = try Directory()
            try directory.write("abcdefgh", to: "source")
            let path = try Path(validating: "\(directory.path)/source")
            let mask: Linux.Kernel.File.Statx.Mask = [.size, .inode, .mountId]
            let atPath = try Linux.Kernel.File.Statx.get(path: path.view, mask: mask)
            let atDescriptor = try Linux.Kernel.File.Statx.get(directory.open("source"), mask: mask)
            #expect(atDescriptor.size == 8)
            #expect(atPath.inode == atDescriptor.inode)
            #expect(atPath.mountId == atDescriptor.mountId)
            #expect(throws: Linux.Kernel.File.Statx.Error.self) {
                try Linux.Kernel.File.Statx.get(ISO.`9945`.Kernel.Descriptor.invalid, mask: mask)
            }
        }

        @Test func `a missing file is not found`() throws {
            let directory = try Directory()

            let path = try Path(validating: "\(directory.path)/absent")

            #expect(throws: Linux.Kernel.File.Statx.Error.notFound) {
                _ = try Linux.Kernel.File.Statx.get(path: path.view)
            }
        }
    }
#endif
