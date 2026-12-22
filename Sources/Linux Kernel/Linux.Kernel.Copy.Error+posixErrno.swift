#if os(Linux)

    internal import Error
    internal import ISO_9945_C_Library

    extension Linux.Kernel.Copy.Error {

        internal init(posixErrno: Int32) {
            switch posixErrno {
            case EBADF:
                self = .invalidDescriptor

            case EXDEV:
                self = .crossDevice

            case ENOSPC:
                self = .noSpace

            case EIO:
                self = .io

            case EACCES, EPERM:
                self = .permissionDenied

            case ENOENT:
                self = .notFound

            case EEXIST:
                self = .exists

            case EINVAL, ENOTSUP, EOPNOTSUPP, ENOSYS:
                self = .unsupported

            default:
                self = .platform(code: .posix(posixErrno))
            }
        }
    }

#endif
