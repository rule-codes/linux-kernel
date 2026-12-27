#if os(Linux)

    public import CPU

    extension CPU.Core {

        public static var count: Count { count(in: Linux.Kernel.Sysfs.Path("/sys/devices/system/cpu")) }

        internal static func count(in directory: Linux.Kernel.Sysfs.Path) -> Count {
            var path = directory
            path.append("/online")
            guard let online = Linux.Kernel.Sysfs.line(at: path) else {
                return Count(_unchecked: Cardinal(1 as UInt))
            }

            var listed = 0
            online.forEachListed { _ in listed &+= 1 }

            let distinct = withUnsafeTemporaryAllocation(
                of: (package: Int, core: Int).self,
                capacity: Swift::max(listed, 1)
            ) { seen in
                var stored = 0
                online.forEachListed { cpu in
                    guard
                        stored < seen.count,
                        let place = place(of: cpu, in: directory),
                        unsafe !seen.prefix(stored).contains(where: { $0 == place })
                    else { return }
                    unsafe seen.initializeElement(at: stored, to: place)
                    stored += 1
                }
                return stored
            }
            return Count(_unchecked: Cardinal(UInt(bitPattern: Swift::max(distinct, 1))))
        }

        private static func place(
            of cpu: UInt,
            in directory: Linux.Kernel.Sysfs.Path
        ) -> (package: Int, core: Int)? {
            var topology = directory
            topology.append("/cpu")
            topology.append(cpu)
            topology.append("/topology/")
            var path = topology
            path.append("core_id")
            guard let core = Linux.Kernel.Sysfs.line(at: path)?.integer else { return nil }
            path = topology
            path.append("physical_package_id")
            return (package: Linux.Kernel.Sysfs.line(at: path)?.integer ?? 0, core: core)
        }
    }

#endif
