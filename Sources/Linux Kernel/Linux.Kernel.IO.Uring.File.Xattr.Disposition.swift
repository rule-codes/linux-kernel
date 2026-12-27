#if os(Linux)

    import ISO_9945
    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    internal import ISO_9945_C_Library

    extension Linux.Kernel.IO.Uring.File.Xattr {

        @frozen public enum Disposition: Hashable {

            case createOrReplace

            case createOnly

            case replaceOnly
        }
    }

    extension Linux.Kernel.IO.Uring.File.Xattr.Disposition {

        @usableFromInline
        var rawBits: UInt32 {
            switch self {
            case .createOrReplace: 0
            case .createOnly: UInt32(truncatingIfNeeded: XATTR_CREATE)
            case .replaceOnly: UInt32(truncatingIfNeeded: XATTR_REPLACE)
            }
        }
    }

#endif
