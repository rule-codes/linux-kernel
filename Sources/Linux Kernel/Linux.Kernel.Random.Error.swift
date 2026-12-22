#if os(Linux) || os(Android) || os(OpenBSD)

    extension Linux.Kernel.Random {

        @frozen public enum Error: Swift.Error, Hashable {

            case interrupted

            case entropyNotReady

            case systemError(Int32)
        }
    }

#endif
