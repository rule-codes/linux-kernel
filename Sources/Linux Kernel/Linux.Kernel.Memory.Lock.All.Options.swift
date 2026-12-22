#if os(Linux)

    import ISO_9945
    import Error
    public import Memory
    import Path

    internal import ISO_9945_C_Library

    extension Memory.Lock.All.Options {

        public static let onFault = Self(rawValue: 4)
    }

#endif
