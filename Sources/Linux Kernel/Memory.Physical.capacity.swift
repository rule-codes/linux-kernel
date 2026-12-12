#if os(Linux)

    public import Memory

    extension Memory.Physical {

        public static var capacity: Memory.Capacity {
            guard let line = Linux.Kernel.Sysfs.line(at: Linux.Kernel.Sysfs.Path("/proc/meminfo")),
                line.hasPrefix("MemTotal:"),
                let kibibytes = line.digits
            else {
                return Memory.Capacity(_unchecked: Cardinal(0 as UInt))
            }

            let (bytes, overflow) = kibibytes.multipliedReportingOverflow(by: 1024)
            return Memory.Capacity(_unchecked: Cardinal(overflow ? UInt.max : bytes))
        }
    }

#endif
