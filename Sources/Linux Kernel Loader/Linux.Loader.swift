#if Loader
    #if os(Linux) || os(FreeBSD) || os(OpenBSD) || os(Android)

        public import Linux_Kernel

        extension Linux_Kernel::Linux {

            @frozen public enum Loader: Sendable {}
        }

    #endif
#endif
