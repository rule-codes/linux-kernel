#if Loader
    #if os(Linux) || os(FreeBSD) || os(OpenBSD) || os(Android)

        internal import Loader_Vocabulary

        extension UnsafeMutableRawPointer {

            @unsafe
            internal init(_ handle: Loader.Library.Handle) {
                unsafe self = handle.rawValue
            }
        }

    #endif
#endif
