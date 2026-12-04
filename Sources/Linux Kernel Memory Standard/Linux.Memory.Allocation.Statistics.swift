public import Cardinal
public import Linux_Kernel

#if os(Linux)
    import Linux_Kernel_Memory_Shims
#endif

extension Linux.Memory.Allocation {

    public struct Statistics: Sendable, Equatable {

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

extension Linux.Memory.Allocation.Statistics {

    public static func capture() -> Self {
        #if os(Linux)
            let stats = tracking_current()
            return Self(
                allocations: Cardinal(UInt(stats.allocations)),
                deallocations: Cardinal(UInt(stats.deallocations)),
                bytesAllocated: Cardinal(UInt(stats.bytes_allocated))
            )
        #else
            return Self()
        #endif
    }

    public static func startTracking() {
        #if os(Linux)
            tracking_start()
        #endif
    }

    public static func stopTracking() -> Self {
        #if os(Linux)
            let stats = tracking_stop()
            return Self(
                allocations: Cardinal(UInt(stats.allocations)),
                deallocations: Cardinal(UInt(stats.deallocations)),
                bytesAllocated: Cardinal(UInt(stats.bytes_allocated))
            )
        #else
            return Self()
        #endif
    }

    public static func resetTracking() {
        #if os(Linux)
            tracking_reset()
        #endif
    }
}
