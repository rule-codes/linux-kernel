#if Loader && os(Linux)
    import ISO_9945
    import ISO_9945_Loader
    import Linux_Kernel_Loader
    import Loader
    import String
    import Testing

    @c(linux_kernel_defined_here)
    public func definedHere() {}

    @Suite struct `Loader.Symbol Tests` {
        @Test func `a symbol is found by default, after this image and in its own library alike`() throws {
            let library = try unsafe ISO.`9945`.Loader.Library.open(path: "libc.so.6", options: [.now, .noDelete])
            let own = try unsafe Loader.Symbol.lookup(name: "getpid", in: .handle(library))
            #expect(try unsafe Loader.Symbol.lookup(name: "getpid", in: .default) == own)
            #expect(try unsafe Loader.Symbol.lookup(name: "getpid", in: .next) == own)
        }

        @Test func `a symbol of a library that is open for its handle alone is found there alone`() throws {
            let library = try unsafe ISO.`9945`.Loader.Library.open(path: "libnss_compat.so.2", options: [.now])
            _ = try unsafe Loader.Symbol.lookup(name: "_nss_compat_endpwent", in: .handle(library))
            #expect(throws: Loader.Error.self) { _ = try unsafe Loader.Symbol.lookup(name: "_nss_compat_endpwent", in: .default) }
        }

        @Test func `the search after this image leaves out what this image defines`() throws {
            let own = try unsafe Loader.Symbol.lookup(name: "linux_kernel_defined_here", in: .default)
            #expect(unsafe own != UnsafeRawPointer(bitPattern: 0))
            #expect(throws: Loader.Error.self) {
                _ = try unsafe Loader.Symbol.lookup(name: "linux_kernel_defined_here", in: .next)
            }
        }

        @Test func `a name no image defines is an error that names it`() {
            do throws(Loader.Error) {
                _ = try unsafe Loader.Symbol.lookup(name: "linux_kernel_no_such_symbol", in: .default)
                Issue.record("the symbol is defined")
            } catch {
                guard case .symbol(let message) = error else {
                    Issue.record("\(error)")
                    return
                }
                let text = message.text
                let span = text.span
                let bytes = span.indices.map { span[$0] }
                #expect(Swift::String(decoding: bytes, as: UTF8.self).contains("linux_kernel_no_such_symbol"))
            }
        }

        @Test func `a library that is not loaded is not loaded by asking for it`() {
            #expect(throws: Loader.Error.self) {
                _ = try unsafe ISO.`9945`.Loader.Library.open(path: "libBrokenLocale.so.1", options: [.now, .noLoad])
            }
        }
    }
#endif
