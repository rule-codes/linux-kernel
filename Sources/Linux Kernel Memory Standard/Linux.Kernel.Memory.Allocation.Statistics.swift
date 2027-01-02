public import Cardinal
public import Linux_Kernel

#if os(Linux)
    import Linux_Kernel_Memory_Shims
#endif

extension Linux.Kernel.Memory.Allocation {

    @frozen public struct Statistics: Equatable {

        public let allocations: Cardinal

        public let deallocations: Cardinal

        public let bytesAllocated: Cardinal

        public init(allocations: Cardinal = .zero, deallocations: Cardinal = .zero, bytesAllocated: Cardinal = .zero) {
            self.allocations = allocations
            self.deallocations = deallocations
            self.bytesAllocated = bytesAllocated
        }
    }
}

extension Linux.Kernel.Memory.Allocation.Statistics {

    public static func capture() -> Self {
        #if os(Linux)
            let counters = unsafe Linux.Kernel.Memory.Allocation.counters.pointee
            return counters.stopped != 0 ? Self(counters.stop) : Self(counters.counted, since: counters.start)
        #else
            return Self()
        #endif
    }

    public static func startTracking() {
        #if os(Linux)
            let counters = unsafe Linux.Kernel.Memory.Allocation.counters
            unsafe counters.pointee.start = counters.pointee.counted
            unsafe counters.pointee.stopped = 0
        #endif
    }

    public static func stopTracking() -> Self {
        #if os(Linux)
            let counters = unsafe Linux.Kernel.Memory.Allocation.counters
            if unsafe counters.pointee.stopped == 0 {
                unsafe counters.pointee.stop = Self.difference(counters.pointee.counted, since: counters.pointee.start)
                unsafe counters.pointee.stopped = 1
            }
            return Self(unsafe counters.pointee.stop)
        #else
            return Self()
        #endif
    }

    public static func resetTracking() {
        #if os(Linux)
            let counters = unsafe Linux.Kernel.Memory.Allocation.counters
            if unsafe counters.pointee.stopped == 0 {
                unsafe counters.pointee.start = counters.pointee.counted
            } else {
                unsafe counters.pointee.stop = tracking_statistics()
            }
        #endif
    }
}

#if os(Linux)
    extension Linux.Kernel.Memory.Allocation {
        static var counters: UnsafeMutablePointer<tracking_counters> { unsafe tracking_thread_counters() }
    }

    extension Linux.Kernel.Memory.Allocation.Statistics {
        init(_ statistics: tracking_statistics) {
            self.init(
                allocations: Cardinal(UInt(statistics.allocations)),
                deallocations: Cardinal(UInt(statistics.deallocations)),
                bytesAllocated: Cardinal(UInt(statistics.bytes_allocated))
            )
        }

        init(_ counted: tracking_statistics, since start: tracking_statistics) {
            self.init(Self.difference(counted, since: start))
        }

        static func difference(_ counted: tracking_statistics, since start: tracking_statistics) -> tracking_statistics {
            tracking_statistics(
                allocations: counted.allocations &- start.allocations,
                deallocations: counted.deallocations &- start.deallocations,
                bytes_allocated: counted.bytes_allocated &- start.bytes_allocated
            )
        }
    }
#endif

extension Linux.Kernel.Memory.Allocation.Statistics: Swift.Hashable {}
