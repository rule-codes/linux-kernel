#if os(Linux)
    import CPU
    import Cardinal
    import ISO_9945_C_Library
    import Memory
    import Ordinal
    @testable import Linux_Kernel
    import Testing

    @Suite struct `Linux.Kernel.Sysfs Tests` {}

    extension Directory {
        fileprivate var root: Linux.Kernel.Sysfs.Path { Linux.Kernel.Sysfs.Path(path) }

        fileprivate func line(_ text: String) throws -> Linux.Kernel.Sysfs.Line? {
            try write(text, to: "line")
            return Linux.Kernel.Sysfs.line(at: Linux.Kernel.Sysfs.Path("\(path)/line"))
        }

        fileprivate func listed(_ text: String) throws -> [UInt] {
            var listed: [UInt] = []
            try #require(try line(text)).forEachListed { listed.append($0) }
            return listed
        }
    }

    extension `Linux.Kernel.Sysfs Tests` {
        @Test func `two nodes give a non-uniform state with their processors`() throws {
            let directory = try Directory()
            try directory.write("0-1\n", to: "online")
            for (node, processors) in ["0-1", "2,4"].enumerated() {
                try directory.makeDirectory("node\(node)")
                try directory.write("\(processors)\n", to: "node\(node)/cpulist")
            }
            func processors(_ ids: UInt...) -> Set<CPU.Logical.ID> {
                Set(ids.map { CPU.Logical.ID(_unchecked: .init($0)) })
            }
            guard case .nonUniform(let nodes) = CPU.NUMA.state(in: directory.root) else {
                Issue.record("two nodes are not uniform")
                return
            }
            let expected = [processors(0, 1), processors(2, 4)]
            #expect(nodes.map { $0.processors } == expected)
            let ids: [CPU.NUMA.Node.ID] = [.init(_unchecked: .init(0 as UInt)), .init(_unchecked: .init(1 as UInt))]
            #expect(nodes.map { $0.id } == ids)
        }

        @Test func `one node is uniform and no directory is unavailable`() throws {
            let directory = try Directory()
            guard case .unavailable = CPU.NUMA.state(in: directory.root) else {
                Issue.record("an empty directory has no state")
                return
            }
            try directory.write("0\n", to: "online")
            guard case .unavailable = CPU.NUMA.state(in: directory.root) else {
                Issue.record("a node that cannot be read is no node")
                return
            }
            try directory.makeDirectory("node0")
            try directory.write("0-3\n", to: "node0/cpulist")
            guard case .uniform = CPU.NUMA.state(in: directory.root) else {
                Issue.record("one node is uniform")
                return
            }
        }

        @Test func `processors of one core count once, and a core without a package is in package zero`() throws {
            let directory = try Directory()
            try directory.write("0-3\n", to: "online")
            let cores = [(core: 0, package: 0), (0, nil), (1, 0), (0, 1)] as [(core: Int, package: Int?)]
            for (processor, place) in cores.enumerated() {
                try directory.makeDirectory("cpu\(processor)")
                try directory.makeDirectory("cpu\(processor)/topology")
                try directory.write("\(place.core)\n", to: "cpu\(processor)/topology/core_id")
                if let package = place.package {
                    try directory.write("\(package)\n", to: "cpu\(processor)/topology/physical_package_id")
                }
            }
            #expect(CPU.Core.count(in: directory.root) == .init(_unchecked: .init(UInt(3))))
        }

        @Test func `a machine that lists no processor with a core has one core`() throws {
            let directory = try Directory()
            #expect(CPU.Core.count(in: directory.root) == .init(_unchecked: .init(UInt(1))))
            try directory.write("0-3\n", to: "online")
            #expect(CPU.Core.count(in: directory.root) == .init(_unchecked: .init(UInt(1))))
        }

        @Test func `cores of one number in packages minus one and one are two`() throws {
            let directory = try Directory()
            try directory.write("0-1\n", to: "online")
            for (processor, package) in [-1, 1].enumerated() {
                try directory.makeDirectory("cpu\(processor)")
                try directory.makeDirectory("cpu\(processor)/topology")
                try directory.write("0\n", to: "cpu\(processor)/topology/core_id")
                try directory.write("\(package)\n", to: "cpu\(processor)/topology/physical_package_id")
            }
            #expect(CPU.Core.count(in: directory.root) == .init(_unchecked: .init(UInt(2))))
        }

        @Test func `a node without a processor list is not counted`() throws {
            let directory = try Directory()
            try directory.write("0-2\n", to: "online")
            for node in [0, 2] {
                try directory.makeDirectory("node\(node)")
                try directory.write("\(node)\n", to: "node\(node)/cpulist")
            }
            guard case .nonUniform(let nodes) = CPU.NUMA.state(in: directory.root) else {
                Issue.record("two nodes are not uniform")
                return
            }
            #expect(nodes.map { UInt($0.id.underlying.rawValue) } == [0, 2])
        }
    }

    extension `Linux.Kernel.Sysfs Tests` {
        @Test func `a list gives each number of its ranges, and nothing for a part that is no range`() throws {
            let directory = try Directory()
            #expect(try directory.listed("0-3,8,10-11\n") == [0, 1, 2, 3, 8, 10, 11])
            #expect(try directory.listed("7") == [7])
            #expect(try directory.listed("5-5\n6\n") == [5])
            #expect(try directory.listed("3-1,-2,4-,1-2-3,x,,9\n") == [9])
            #expect(try directory.listed("18446744073709551614-18446744073709551615\n") == [.max - 1, .max])
            #expect(try directory.listed("18446744073709551616,30000000000000000000,1\n") == [1])
        }

        @Test func `a line is read up to its end or 4096 bytes`() throws {
            let directory = try Directory()
            #expect(try directory.listed(String(repeating: "0", count: 4095) + "12") == [1])
            #expect(try directory.line("") == nil)
        }

        @Test func `an integer has at most one sign and nothing beside its digits`() throws {
            let directory = try Directory()
            #expect(try directory.line("12\n")?.integer == 12)
            #expect(try directory.line("-1\n")?.integer == -1)
            #expect(try directory.line("9223372036854775807\n")?.integer == .max)
            for text in ["\n", "-\n", "--1\n", "1-1\n", "1a\n", "/\n", ":\n", "9223372036854775808\n"] {
                #expect(try directory.line(text)?.integer == nil, "\(text)")
            }
        }

        @Test func `the capacity is the number of kibibytes after its name`() throws {
            let directory = try Directory()
            func capacity(_ text: String) throws -> Memory.Capacity {
                try directory.write(text, to: "meminfo")
                return Memory.Physical.capacity(in: Linux.Kernel.Sysfs.Path("\(directory.path)/meminfo"))
            }
            #expect(try capacity("MemTotal:       16384256 kB\nMemFree: 1 kB\n") == .init(_unchecked: .init(16_384_256 * 1024 as UInt)))
            #expect(try capacity("MemTotal: 18446744073709551615 kB\n") == .init(_unchecked: .init(UInt.max)))
            #expect(try capacity("MemFree:  1 kB\n") == .init(_unchecked: .init(0 as UInt)))
            #expect(try capacity("MemTotal\n") == .init(_unchecked: .init(0 as UInt)))
        }

        @Test func `a file is closed once its line is read`() throws {
            var ends: [Int32] = [-1, -1]
            try #require(unsafe pipe(&ends) == 0)
            defer { close(ends[1]) }
            try #require(unsafe write(ends[1], "7\n", 2) == 2)
            #expect(Linux.Kernel.Sysfs.line(at: Linux.Kernel.Sysfs.Path("/proc/self/fd/\(ends[0])"))?.integer == 7)
            close(ends[0])
            var writer = pollfd(fd: ends[1], events: Int16(POLLOUT), revents: 0)
            #expect(unsafe poll(&writer, 1, 0) == 1)
            #expect(writer.revents & Int16(POLLERR) != 0)
        }

        @Test func `a path that does not fit names no file`() throws {
            let directory = try Directory()
            try directory.write("1\n", to: "file")
            func line(_ length: Int) -> Linux.Kernel.Sysfs.Line? {
                var path = directory.root
                path.append(String(repeating: "/", count: length - directory.path.utf8.count - 4))
                path.append("file")
                return Linux.Kernel.Sysfs.line(at: path)
            }
            #expect(line(255)?.integer == 1)
            #expect(line(256) == nil)
        }
    }
#endif
