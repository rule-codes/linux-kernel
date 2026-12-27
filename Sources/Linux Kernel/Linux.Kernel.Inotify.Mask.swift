#if os(Linux)

    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.Inotify {

        @frozen public struct Mask: OptionSet, Hashable {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.Inotify.Mask {

        public static let access = Self(rawValue: UInt32(truncatingIfNeeded: IN_ACCESS))

        public static let modify = Self(rawValue: UInt32(truncatingIfNeeded: IN_MODIFY))

        public static let attributes = Self(rawValue: UInt32(truncatingIfNeeded: IN_ATTRIB))

        public static let closeWrite = Self(rawValue: UInt32(truncatingIfNeeded: IN_CLOSE_WRITE))

        public static let closeNoWrite = Self(rawValue: UInt32(truncatingIfNeeded: IN_CLOSE_NOWRITE))

        public static let open = Self(rawValue: UInt32(truncatingIfNeeded: IN_OPEN))

        public static let movedFrom = Self(rawValue: UInt32(truncatingIfNeeded: IN_MOVED_FROM))

        public static let movedTo = Self(rawValue: UInt32(truncatingIfNeeded: IN_MOVED_TO))

        public static let create = Self(rawValue: UInt32(truncatingIfNeeded: IN_CREATE))

        public static let delete = Self(rawValue: UInt32(truncatingIfNeeded: IN_DELETE))

        public static let deleteSelf = Self(rawValue: UInt32(truncatingIfNeeded: IN_DELETE_SELF))

        public static let moveSelf = Self(rawValue: UInt32(truncatingIfNeeded: IN_MOVE_SELF))

        public static let unmount = Self(rawValue: UInt32(truncatingIfNeeded: IN_UNMOUNT))

        public static let overflow = Self(rawValue: UInt32(truncatingIfNeeded: IN_Q_OVERFLOW))

        public static let ignored = Self(rawValue: UInt32(truncatingIfNeeded: IN_IGNORED))

        public static let onlyDirectory = Self(rawValue: UInt32(truncatingIfNeeded: IN_ONLYDIR))

        public static let noFollow = Self(rawValue: UInt32(truncatingIfNeeded: IN_DONT_FOLLOW))

        public static let excludeUnlinked = Self(rawValue: UInt32(truncatingIfNeeded: IN_EXCL_UNLINK))

        public static let createOnly = Self(rawValue: UInt32(truncatingIfNeeded: IN_MASK_CREATE))

        public static let append = Self(rawValue: UInt32(truncatingIfNeeded: IN_MASK_ADD))

        public static let isDirectory = Self(rawValue: UInt32(truncatingIfNeeded: IN_ISDIR))

        public static let once = Self(rawValue: UInt32(truncatingIfNeeded: IN_ONESHOT))
    }

    extension UInt32 {

        public init(_ mask: Linux.Kernel.Inotify.Mask) {
            self = mask.rawValue
        }
    }

#endif
