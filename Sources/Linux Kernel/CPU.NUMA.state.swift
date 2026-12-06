#if os(Linux)

    public import CPU

    extension CPU.NUMA {

        /// The online NUMA nodes under `/sys/devices/system/node`, each with its `cpulist`.
        public static var state: State {
            let base = "/sys/devices/system/node"

            guard let online = Linux.Kernel.Sysfs.list(at: "\(base)/online") else {
                return .unavailable
            }

            let nodes: [Node] = online.sorted().compactMap { number in
                guard let id = UInt(exactly: number),
                    let processors = Linux.Kernel.Sysfs.list(at: "\(base)/node\(number)/cpulist")
                else {
                    return nil
                }
                return Node(
                    id: Node.ID(_unchecked: Ordinal(id)),
                    processors: Set(
                        processors.compactMap { UInt(exactly: $0) }.map { CPU.Logical.ID(_unchecked: Ordinal($0)) }
                    )
                )
            }

            switch nodes.count {
            case 0:
                return .unavailable

            case 1:
                return .uniform

            default:
                return .nonUniform(nodes: nodes)
            }
        }
    }

#endif
