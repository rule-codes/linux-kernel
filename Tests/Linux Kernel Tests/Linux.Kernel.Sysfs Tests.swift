#if os(Linux)
    import CPU
    @testable import Linux_Kernel
    import Testing

    @Suite struct `Linux.Kernel.Sysfs Tests` {}

    extension Directory {
        fileprivate var root: Linux.Kernel.Sysfs.Path {
            var root = Linux.Kernel.Sysfs.Path("")
            for byte in path.utf8 {
                root.bytes[root.count] = CChar(bitPattern: byte)
                root.count += 1
            }
            return root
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
    }
#endif
