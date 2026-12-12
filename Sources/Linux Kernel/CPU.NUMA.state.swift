#if os(Linux)

    public import CPU

    extension CPU.NUMA {

        public static var state: State {
            typealias Sysfs = Linux.Kernel.Sysfs
            guard let online = Sysfs.line(at: Sysfs.Path("/sys/devices/system/node/online")) else {
                return .unavailable
            }

            var readable = 0
            online.forEachListed { number in
                if number >= 0, Self.processors(ofNode: number) != nil { readable += 1 }
            }

            switch readable {
            case 0:
                return .unavailable

            case 1:
                return .uniform

            default:
                var nodes: [Node] = []
                nodes.reserveCapacity(readable)
                online.forEachListed { number in
                    guard let id = UInt(exactly: number), let processors = Self.processors(ofNode: number) else {
                        return
                    }
                    var set = Set<CPU.Logical.ID>()
                    processors.forEachListed { processor in
                        if let processor = UInt(exactly: processor) {
                            set.insert(CPU.Logical.ID(_unchecked: Ordinal(processor)))
                        }
                    }
                    nodes.append(Node(id: Node.ID(_unchecked: Ordinal(id)), processors: set))
                }
                return .nonUniform(nodes: nodes)
            }
        }

        private static func processors(ofNode number: Int) -> Linux.Kernel.Sysfs.Line? {
            var path = Linux.Kernel.Sysfs.Path("/sys/devices/system/node/node")
            path.append(number)
            path.append("/cpulist")
            return Linux.Kernel.Sysfs.line(at: path)
        }
    }

#endif
