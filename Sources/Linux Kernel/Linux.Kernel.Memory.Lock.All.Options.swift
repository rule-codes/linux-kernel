#if os(Linux)

    import ISO_9945
    import Error
    public import Memory
    import Path

    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension Memory.Lock.All.Options {

        public static let onFault = Self(rawValue: 4)
    }

#endif
