extension Linux.Kernel.Thread {

    public enum Affinity: Sendable {}
}

#if os(Linux) || os(Android) || os(OpenBSD)

    import Error

    internal import Linux_Kernel_Shims

    internal import ISO_9945_C_Library

    extension Linux.Kernel.Thread.Affinity {

        public static func setMask(
            tid: Int32 = 0,
            cores: Set<Int>
        ) throws(Linux.Kernel.Thread.Affinity.Error) {
            var mask = InlineArray<16, UInt64>(repeating: 0)
            for core in cores {
                guard core >= 0, core < 1024 else { throw .platform(.posix(EINVAL)) }
                mask[core / 64] |= 1 << UInt64(core % 64)
            }
            let result = mask.span.withUnsafeBytes { bytes in
                unsafe swift_sched_setaffinity(tid, bytes.count, bytes.baseAddress)
            }
            guard result == 0 else {
                throw .platform(.posix(errno))
            }
        }

        public static func cores(
            tid: Int32 = 0
        ) throws(Linux.Kernel.Thread.Affinity.Error) -> Set<Int> {
            var mask = InlineArray<16, UInt64>(repeating: 0)
            var span = mask.mutableSpan
            let written = span.withUnsafeMutableBytes { bytes in
                unsafe swift_sched_getaffinity(tid, bytes.count, bytes.baseAddress)
            }
            guard written >= 0 else {
                throw .platform(.posix(errno))
            }
            var count = 0
            for index in mask.indices { count &+= mask[index].nonzeroBitCount }
            var cores = Set<Int>(minimumCapacity: count)
            for index in mask.indices {
                var word = mask[index]
                while word != 0 {
                    cores.insert(index &* 64 &+ word.trailingZeroBitCount)
                    word &= word - 1
                }
            }
            return cores
        }
    }

#endif
