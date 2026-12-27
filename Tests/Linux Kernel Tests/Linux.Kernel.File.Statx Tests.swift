#if os(Linux)
    import ISO_9945
    import ISO_9945_C_Library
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

        @Test func `the device numbers of the null device are those stat gives`() throws {
            let path: Path = "/dev/null"
            let metadata = try Linux.Kernel.File.Statx.get(path: path.view)
            var standard = stat()
            try #require(unsafe stat("/dev/null", &standard) == 0)
            let device = UInt64(standard.st_dev)
            #expect(metadata.rdevMajor == 1)
            #expect(metadata.rdevMinor == 3)
            #expect(UInt64(metadata.deviceMajor) == (device >> 8) & 0xFFF | (device >> 32) & ~0xFFF)
            #expect(UInt64(metadata.deviceMinor) == device & 0xFF | (device >> 12) & 0xFFFF_FF00)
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
