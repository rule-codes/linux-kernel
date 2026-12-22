#if os(Linux)

    public import CPU

    extension CPU.Core {

        public static var count: Count { count(in: Linux.Kernel.Sysfs.Path("/sys/devices/system/cpu")) }

        internal static func count(in directory: Linux.Kernel.Sysfs.Path) -> Count {
            typealias Sysfs = Linux.Kernel.Sysfs
            var onlinePath = directory
            onlinePath.append("/online")
            guard let online = Sysfs.line(at: onlinePath) else {
                return Count(_unchecked: Cardinal(1 as UInt))
            }

            var listed = 0
            online.forEachListed { _ in listed += 1 }

            let distinct = withUnsafeTemporaryAllocation(
                of: (package: Int, core: Int).self,
                capacity: Swift::max(listed, 1)
            ) { seen in
                var stored = 0
                online.forEachListed { cpu in
                    guard stored < listed else { return }
                    var topology = directory
                    topology.append("/cpu")
                    topology.append(cpu)
                    topology.append("/topology/")
                    var corePath = topology
                    corePath.append("core_id")
                    guard let core = Sysfs.line(at: corePath)?.integer else { return }
                    var packagePath = topology
                    packagePath.append("physical_package_id")
                    let package = Sysfs.line(at: packagePath)?.integer ?? 0
                    var index = 0
                    while index < stored {
                        if unsafe seen[index] == (package, core) { return }
                        index += 1
                    }
                    unsafe seen.initializeElement(at: stored, to: (package, core))
                    stored += 1
                }
                return stored
            }

            guard let count = UInt(exactly: distinct), count > 0 else {
                return Count(_unchecked: Cardinal(1 as UInt))
            }
            return Count(_unchecked: Cardinal(count))
        }
    }

#endif
