#if Loader
    #if os(Linux) || os(FreeBSD) || os(OpenBSD) || os(Android)

        public import Loader
        internal import ISO_9945
        internal import ISO_9945_Loader
        internal import Linux_Kernel_Shims

        extension Loader.Symbol.Scope {

            @unsafe
            fileprivate var dlsymHandle: UnsafeMutableRawPointer? {
                switch unsafe self {
                case .handle(let h):
                    return unsafe UnsafeMutableRawPointer(h)

                case .default:
                    return unsafe swift_RTLD_DEFAULT()

                case .next:
                    return unsafe swift_RTLD_NEXT()
                }
            }
        }

        extension Loader.Symbol {

            @unsafe
            public static func lookup(
                name: UnsafePointer<CChar>,
                in scope: Scope
            ) throws(Loader.Error) -> UnsafeRawPointer {
                try unsafe Loader.Symbol.lookup(name: name, handle: scope.dlsymHandle)
            }
        }

    #endif
#endif
