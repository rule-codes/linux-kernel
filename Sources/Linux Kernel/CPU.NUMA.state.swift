#if os(Linux)

    public import CPU

    extension CPU.NUMA {

        public static var state: State { state(in: Linux.Kernel.Sysfs.Path("/sys/devices/system/node")) }

        internal static func state(in directory: Linux.Kernel.Sysfs.Path) -> State {
            var onlinePath = directory
            onlinePath.append("/online")
            guard let online = Linux.Kernel.Sysfs.line(at: onlinePath) else {
                return .unavailable
            }

            var readable = 0
            online.forEachListed { number in
                if number >= 0, processors(ofNode: number, in: directory) != nil { readable += 1 }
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
                    guard let id = UInt(exactly: number), let processors = processors(ofNode: number, in: directory) else {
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

        private static func processors(
            ofNode number: Int,
            in directory: Linux.Kernel.Sysfs.Path
        ) -> Linux.Kernel.Sysfs.Line? {
            var path = directory
            path.append("/node")
            path.append(number)
            path.append("/cpulist")
            return Linux.Kernel.Sysfs.line(at: path)
        }
    }

#endif
