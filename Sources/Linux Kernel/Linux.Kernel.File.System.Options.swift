#if os(Linux)

    public import ISO_9945

    extension ISO.`9945`.Kernel.File.System.Options {

        public static let noDevices = Self(rawValue: 0x4)

        public static let noExecution = Self(rawValue: 0x8)

        public static let synchronous = Self(rawValue: 0x10)

        public static let mandatoryLocks = Self(rawValue: 0x40)

        public static let noAccessTime = Self(rawValue: 0x400)

        public static let noDirectoryAccessTime = Self(rawValue: 0x800)

        public static let relativeAccessTime = Self(rawValue: 0x1000)

        public static let noSymlinkFollow = Self(rawValue: 0x2000)
    }

#endif
