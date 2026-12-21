#if os(Linux)
    #if canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #endif

    import Testing

    import Error
    import Memory
    @testable import Linux_Kernel

    private typealias Kernel = Linux.Kernel

    extension Kernel.Event.Poll.Error {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Kernel.Event.Poll.Error.Test.Unit {
        @Test
        func `create case stores error code`() {
            let code = Error::Error.Code.posix(EINVAL)
            let error = Kernel.Event.Poll.Error.create(code)
            if case .create(let storedCode) = error {
                #expect(storedCode == code)
            } else {
                Issue.record("Expected .create case")
            }
        }

        @Test
        func `ctl case stores error code`() {
            let code = Error::Error.Code.posix(EBADF)
            let error = Kernel.Event.Poll.Error.ctl(code)
            if case .ctl(let storedCode) = error {
                #expect(storedCode == code)
            } else {
                Issue.record("Expected .ctl case")
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `wait case stores error code`() {
            let code = Error::Error.Code.posix(EFAULT)
            let error = Kernel.Event.Poll.Error.wait(code)
            if case .wait(let storedCode) = error {
                #expect(storedCode == code)
            } else {
                Issue.record("Expected .wait case")
            }
        }

        @Test
        func `interrupted case exists`() {
            let error = Kernel.Event.Poll.Error.interrupted
            if case .interrupted = error {

            } else {
                Issue.record("Expected .interrupted case")
            }
        }
    }

    extension Kernel.Event.Poll.Error.Test.Unit {
        @Test
        func `create description format`() {
            let code = Error::Error.Code.posix(EINVAL)
            let error = Kernel.Event.Poll.Error.create(code)
            #expect(error.description.contains("epoll_create1 failed"))
        }

        @Test
        func `ctl description format`() {
            let code = Error::Error.Code.posix(EBADF)
            let error = Kernel.Event.Poll.Error.ctl(code)
            #expect(error.description.contains("epoll_ctl failed"))
        }

        @Test(.timeLimit(.minutes(1)))
        func `wait description format`() {
            let code = Error::Error.Code.posix(EFAULT)
            let error = Kernel.Event.Poll.Error.wait(code)
            #expect(error.description.contains("epoll_wait failed"))
        }

        @Test
        func `interrupted description`() {
            let error = Kernel.Event.Poll.Error.interrupted
            #expect(error.description == "operation interrupted")
        }
    }

    extension Kernel.Event.Poll.Error.Test.Unit {
        @Test
        func `Error conforms to Swift.Error`() {
            let error: any Swift::Error = Kernel.Event.Poll.Error.interrupted
            #expect(error is Kernel.Event.Poll.Error)
        }

        @Test
        func `Error is Sendable`() {
            let error: any Sendable = Kernel.Event.Poll.Error.interrupted
            #expect(error is Kernel.Event.Poll.Error)
        }

        @Test
        func `Error is Equatable`() {
            let code = Error::Error.Code.posix(EINVAL)
            let a = Kernel.Event.Poll.Error.create(code)
            let b = Kernel.Event.Poll.Error.create(code)
            let c = Kernel.Event.Poll.Error.ctl(code)
            #expect(a == b)
            #expect(a != c)
        }

        @Test
        func `Error is Hashable`() {
            var set = Set<Kernel.Event.Poll.Error>()
            set.insert(.interrupted)
            set.insert(.create(Error::Error.Code.posix(EINVAL)))
            set.insert(.interrupted)
            #expect(set.count == 2)
        }
    }

    extension Kernel.Event.Poll.Error.Test.EdgeCase {
        @Test
        func `different error codes are not equal`() {
            let error1 = Kernel.Event.Poll.Error.create(Error::Error.Code.posix(EINVAL))
            let error2 = Kernel.Event.Poll.Error.create(Error::Error.Code.posix(ENOMEM))
            #expect(error1 != error2)
        }

        @Test
        func `same code different case not equal`() {
            let code = Error::Error.Code.posix(EINVAL)
            let error1 = Kernel.Event.Poll.Error.create(code)
            let error2 = Kernel.Event.Poll.Error.ctl(code)
            #expect(error1 != error2)
        }

        @Test
        func `interrupted equals itself`() {
            #expect(Kernel.Event.Poll.Error.interrupted == .interrupted)
        }
    }
#endif
