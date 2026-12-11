#if Loader
    #if os(Linux) || os(FreeBSD) || os(OpenBSD) || os(Android)

        public import Loader_Vocabulary
        internal import String
        #if canImport(Glibc)
            internal import Glibc
        #elseif canImport(Musl)
            internal import Musl
        #endif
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
            // swift-linter:disable:next unsafe pointer in public signature
            // REASON: A resolved symbol is an address in a loaded library, so a pointer is the point of the declaration.
            public static func lookup(
                name: UnsafePointer<CChar>,
                in scope: Scope
            ) throws(Loader.Error) -> UnsafeRawPointer {
                _ = unsafe dlerror()

                let sym = unsafe dlsym(scope.dlsymHandle, name)

                if let errorCStr = unsafe dlerror() {
                    let u8Ptr = unsafe UnsafeRawPointer(errorCStr).assumingMemoryBound(to: UInt8.self)
                    let view = unsafe String::String.Borrowed(
                        u8Ptr,
                        count: String::String.count(of: u8Ptr)
                    )
                    throw .symbol(unsafe Loader.Message(copying: view))
                }

                guard let sym = unsafe sym else {
                    throw .symbol(Loader.Message(ascii: "symbol resolved to NULL (no dlerror)"))
                }

                return UnsafeRawPointer(sym)
            }
        }

    #endif
#endif
