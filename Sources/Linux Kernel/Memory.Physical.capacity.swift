#if os(Linux)

    public import Memory

    extension Memory.Physical {

        public static var capacity: Memory.Capacity {
            capacity(in: Linux.Kernel.Sysfs.Path("/proc/meminfo"))
        }

        internal static func capacity(in path: Linux.Kernel.Sysfs.Path) -> Memory.Capacity {
            guard let kibibytes = Linux.Kernel.Sysfs.line(at: path)?.value(named: "MemTotal:") else {
                return Memory.Capacity(_unchecked: Cardinal(0 as UInt))
            }
            let (bytes, overflow) = kibibytes.multipliedReportingOverflow(by: 1024)
            return Memory.Capacity(_unchecked: Cardinal(overflow ? UInt.max : bytes))
        }
    }

#endif
