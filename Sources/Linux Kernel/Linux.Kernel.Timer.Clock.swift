#if os(Linux)

    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension Linux.Kernel.Timer {

        @frozen public enum Clock: Sendable, Hashable {

            case monotonic

            case boottime

            case realtime
        }
    }

    extension Linux.Kernel.Timer.Clock {

        @usableFromInline
        var id: Int32 {
            switch self {
            case .monotonic: Int32(CLOCK_MONOTONIC)
            case .boottime: Int32(CLOCK_BOOTTIME)
            case .realtime: Int32(CLOCK_REALTIME)
            }
        }
    }

#endif
