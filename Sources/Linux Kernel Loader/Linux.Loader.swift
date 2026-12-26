#if Loader
    #if os(Linux) || os(FreeBSD) || os(OpenBSD) || os(Android)

        public import Linux

        extension Linux::Linux {

            @frozen public enum Loader: Sendable {}
        }

    #endif
#endif
