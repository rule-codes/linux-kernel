#if os(Linux)

    internal import Linux_Kernel_Shims

    extension Linux.Memory.Allocation {

        public static func collect() {
            swift_linux_memory_collect()
        }
    }
#endif
