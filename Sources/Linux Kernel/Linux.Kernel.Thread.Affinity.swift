extension Linux.Kernel.Thread {

    @frozen public enum Affinity: Sendable {}
}

#if os(Linux) || os(Android) || os(OpenBSD)

    import Error

    internal import Linux_Kernel_Shims

    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #elseif canImport(Bionic)
        internal import Bionic
    #endif

    extension Linux.Kernel.Thread.Affinity {

        public static func setMask(
            tid: Int32 = 0,
            cores: Set<Int>
        ) throws(Linux.Kernel.Thread.Affinity.Error) {
            var mask = cpu_set_t()

            withUnsafeMutablePointer(to: &mask) { ptr in
                let rawPtr = UnsafeMutableRawPointer(ptr)
                unsafe rawPtr.initializeMemory(
                    as: UInt8.self,
                    repeating: 0,
                    count: MemoryLayout<cpu_set_t>.size
                )
            }

            for cpu in cores {
                withUnsafeMutablePointer(to: &mask) { maskPtr in
                    let cpusPerLong = MemoryLayout<UInt>.size * 8
                    let index = cpu / cpusPerLong
                    let offset = cpu % cpusPerLong
                    unsafe maskPtr.withMemoryRebound(
                        to: UInt.self,
                        capacity: MemoryLayout<cpu_set_t>.size / MemoryLayout<UInt>.size
                    ) { longs in
                        unsafe longs[index] |= UInt(1) << offset
                    }
                }
            }

            let result = withUnsafePointer(to: &mask) { maskPtr -> Int32 in
                unsafe swift_sched_setaffinity(
                    tid,
                    MemoryLayout<cpu_set_t>.size,
                    UnsafeRawPointer(maskPtr)
                )
            }

            guard result == 0 else {
                throw .platform(.posix(errno))
            }
        }

        public static func cores(
            tid: Int32 = 0
        ) throws(Linux.Kernel.Thread.Affinity.Error) -> Set<Int> {
            let bitsPerWord = MemoryLayout<UInt>.size * 8
            let capacity = MemoryLayout<cpu_set_t>.size / MemoryLayout<UInt>.size
            var mask = cpu_set_t()

            let written = withUnsafeMutablePointer(to: &mask) { maskPtr -> Int32 in
                unsafe swift_sched_getaffinity(
                    tid,
                    MemoryLayout<cpu_set_t>.size,
                    UnsafeMutableRawPointer(maskPtr)
                )
            }

            guard written >= 0 else {
                throw .platform(.posix(errno))
            }

            let words = Swift::min(Int(written) / MemoryLayout<UInt>.size, capacity)
            return withUnsafeMutablePointer(to: &mask) { maskPtr in
                unsafe maskPtr.withMemoryRebound(to: UInt.self, capacity: capacity) { longs in
                    var count = 0
                    for index in 0..<words { count += unsafe longs[index].nonzeroBitCount }
                    var cores = Set<Int>(minimumCapacity: count)
                    for index in 0..<words {
                        var word = unsafe longs[index]
                        while word != 0 {
                            cores.insert(index * bitsPerWord + word.trailingZeroBitCount)
                            word &= word - 1
                        }
                    }
                    return cores
                }
            }
        }
    }

#endif
