#if os(Linux) && !DEBUG
    import Benchmark
    import ISO_9945_Kernel_Process
    import Linux_Kernel_Process
    import Testing

    extension Allocations {

        // CEILING: The array is one allocation; each file path is one, and so is each region name of more than 15 bytes.
        @Test
        func `Linux.Process.Map.init(of:) allocates what its mappings hold`() throws {
            let process = ISO.`9945`.Kernel.Process.ID.current
            let held = try Linux.Process.Map(of: process).mappings.count { mapping in
                switch mapping.backing {
                case .file, .deleted: true
                case .region(.anonymous(let name)), .region(.other(let name)): name.utf8.count > 15
                default: false
                }
            }
            Self.record("Linux.Process.Map.init(of:)", expected: UInt(held) + 1) {
                do throws(Linux.Process.Error) {
                    Benchmark.consume(try Linux.Process.Map(of: process))
                } catch {}
            }
        }

        // CEILING: The array of mounts is one; the root, mount point, options, tags and superblock options of the mount are one each. The reading call reads the mount table of its machine, so the parsing of a fixed one is counted for it.
        @Test
        func `Linux.Mount.Table.init(of:) allocates what its mounts hold`() {
            let text = "36 35 98:0 / /mnt rw,noatime shared:1 - ext4 /dev/root rw,errors=continue\n"
            Self.record("Linux.Mount.Table.init(of:)", expected: 6) {
                do throws(Linux.Process.Error) {
                    Benchmark.consume(try Linux.Mount.Table(parsing: text))
                } catch {}
            }
        }

        // CEILING: The backing of a file holds its path: one allocation.
        @Test
        func `Linux.Process.Mapping.Backing.init(_:) owns its path`() {
            Self.record("Linux.Process.Mapping.Backing.init(_:)", expected: 1) {
                Benchmark.consume(Linux.Process.Mapping.Backing("/usr/lib/libc.so.6 (deleted)"))
            }
        }
    }
#endif
