#if os(Linux) || os(Android) || os(OpenBSD)
    internal import ISO_9945_C_Library

    extension Linux.Kernel.Random {

        @frozen public enum Error: Swift.Error, Hashable {

            case interrupted

            case entropyNotReady

            case systemError(Int32)
        }
    }

    extension Linux.Kernel.Random.Error {

        internal init(_ code: Int32) {
            self =
                switch code {
                case EINTR: .interrupted
                case EAGAIN: .entropyNotReady
                default: .systemError(code)
                }
        }
    }

#endif
