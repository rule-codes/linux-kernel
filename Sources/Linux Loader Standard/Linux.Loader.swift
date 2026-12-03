#if Loader
    #if os(Linux) || os(FreeBSD) || os(OpenBSD) || os(Android)

        @_exported public import Linux_Kernel
        @_exported public import Loader_Vocabulary

        extension Linux_Kernel::Linux {

            public enum Loader: Sendable {}
        }

    #endif
#endif
