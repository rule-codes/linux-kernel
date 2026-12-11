#if os(Linux) || os(Android) || os(OpenBSD)

    extension Linux.Kernel.Random {

        @frozen public enum Error: Swift.Error, Sendable, Hashable {

            case interrupted

            case entropyNotReady

            case systemError(Int32)
        }
    }

#endif
