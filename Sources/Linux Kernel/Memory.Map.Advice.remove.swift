#if os(Linux)

    public import Memory
    internal import ISO_9945_C_Library

    extension Memory.Map.Advice {

        public static var remove: Self {
            Self(rawValue: MADV_REMOVE)
        }

        public static var dontDump: Self {
            Self(rawValue: MADV_DONTDUMP)
        }

        public static var doDump: Self {
            Self(rawValue: MADV_DODUMP)
        }

        public static var hugePage: Self {
            Self(rawValue: MADV_HUGEPAGE)
        }

        public static var noHugePage: Self {
            Self(rawValue: MADV_NOHUGEPAGE)
        }
    }

#endif
