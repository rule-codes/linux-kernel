#if os(Linux)
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import Linux_Kernel
    import Testing

    @Suite
    struct `Error.Code Tests` {}

    extension `Error.Code Tests` {
        static let platform: [(code: Error::Error.Code, number: Int32)] = [
            (.EADV, EADV),
            (.EBADE, EBADE),
            (.EBADFD, EBADFD),
            (.EBADR, EBADR),
            (.EBADRQC, EBADRQC),
            (.EBADSLT, EBADSLT),
            (.EBFONT, EBFONT),
            (.ECHRNG, ECHRNG),
            (.ECOMM, ECOMM),
            (.EDEADLOCK, EDEADLOCK),
            (.EDOTDOT, EDOTDOT),
            (.EHOSTDOWN, EHOSTDOWN),
            (.EHWPOISON, EHWPOISON),
            (.EISNAM, EISNAM),
            (.EKEYEXPIRED, EKEYEXPIRED),
            (.EKEYREJECTED, EKEYREJECTED),
            (.EKEYREVOKED, EKEYREVOKED),
            (.EL2HLT, EL2HLT),
            (.EL2NSYNC, EL2NSYNC),
            (.EL3HLT, EL3HLT),
            (.EL3RST, EL3RST),
            (.ELIBACC, ELIBACC),
            (.ELIBBAD, ELIBBAD),
            (.ELIBEXEC, ELIBEXEC),
            (.ELIBMAX, ELIBMAX),
            (.ELIBSCN, ELIBSCN),
            (.ELNRNG, ELNRNG),
            (.EMEDIUMTYPE, EMEDIUMTYPE),
            (.ENAVAIL, ENAVAIL),
            (.ENOANO, ENOANO),
            (.ENOCSI, ENOCSI),
            (.ENODATA, ENODATA),
            (.ENOKEY, ENOKEY),
            (.ENOMEDIUM, ENOMEDIUM),
            (.ENONET, ENONET),
            (.ENOPKG, ENOPKG),
            (.ENOSR, ENOSR),
            (.ENOSTR, ENOSTR),
            (.ENOTBLK, ENOTBLK),
            (.ENOTNAM, ENOTNAM),
            (.ENOTUNIQ, ENOTUNIQ),
            (.EPFNOSUPPORT, EPFNOSUPPORT),
            (.EREMCHG, EREMCHG),
            (.EREMOTE, EREMOTE),
            (.EREMOTEIO, EREMOTEIO),
            (.ERESTART, ERESTART),
            (.ERFKILL, ERFKILL),
            (.ESHUTDOWN, ESHUTDOWN),
            (.ESRMNT, ESRMNT),
            (.ESTRPIPE, ESTRPIPE),
            (.ETIME, ETIME),
            (.ETOOMANYREFS, ETOOMANYREFS),
            (.EUCLEAN, EUCLEAN),
            (.EUNATCH, EUNATCH),
            (.EUSERS, EUSERS),
            (.EXFULL, EXFULL),
        ]

        static let standard: [Error::Error.Code] = [
            .E2BIG, .EACCES, .EADDRINUSE, .EADDRNOTAVAIL, .EAFNOSUPPORT, .EAGAIN, .EALREADY, .EBADF, .EBADMSG, .EBUSY, .ECANCELED, .ECHILD,
            .ECONNABORTED, .ECONNREFUSED, .ECONNRESET, .EDEADLK, .EDESTADDRREQ, .EDOM, .EDQUOT, .EEXIST, .EFAULT, .EFBIG, .EHOSTUNREACH, .EIDRM,
            .EILSEQ, .EINPROGRESS, .EINTR, .EINVAL, .EIO, .EISCONN, .EISDIR, .ELOOP, .EMFILE, .EMLINK, .EMSGSIZE, .EMULTIHOP, .ENAMETOOLONG,
            .ENETDOWN, .ENETRESET, .ENETUNREACH, .ENFILE, .ENOBUFS, .ENODEV, .ENOENT, .ENOEXEC, .ENOLCK, .ENOLINK, .ENOMEM, .ENOMSG, .ENOPROTOOPT,
            .ENOSPC, .ENOSYS, .ENOTCONN, .ENOTDIR, .ENOTEMPTY, .ENOTRECOVERABLE, .ENOTSOCK, .ENOTSUP, .ENOTTY, .ENXIO, .EOPNOTSUPP, .EOVERFLOW,
            .EOWNERDEAD, .EPERM, .EPIPE, .EPROTO, .EPROTONOSUPPORT, .EPROTOTYPE, .ERANGE, .EROFS, .ESOCKTNOSUPPORT, .ESPIPE, .ESRCH, .ESTALE,
            .ETIMEDOUT, .ETXTBSY, .EWOULDBLOCK, .EXDEV,
        ]
    }

    extension `Error.Code Tests` {
        @Test(arguments: `Error.Code Tests`.platform)
        func `a name only Linux has equals the C library's number`(code: Error::Error.Code, number: Int32) {
            #expect(code.posix == number)
        }

        @Test(arguments: `Error.Code Tests`.platform)
        func `a name only Linux has has a message`(code: Error::Error.Code, number: Int32) throws {
            let message = try #require(code.posixMessage)
            #expect(!message.isEmpty)
            #expect(!message.hasPrefix("Unknown error"))
        }

        @Test
        func `EAGAIN, EDEADLK and EOPNOTSUPP each have one second name`() {
            let names = `Error.Code Tests`.standard + `Error.Code Tests`.platform.map(\.code)
            let shared = Dictionary(grouping: names, by: \.self).filter { $0.value.count > 1 }
            #expect(Set(shared.keys) == [.EAGAIN, .EDEADLK, .EOPNOTSUPP])
            #expect(shared.values.allSatisfy { $0.count == 2 })
        }

        @Test
        func `every error number of Linux has a name`() {
            let names = `Error.Code Tests`.standard + `Error.Code Tests`.platform.map(\.code)
            #expect(Set(names.compactMap(\.posix)) == Set(1...EHWPOISON).subtracting([41, 58]))
        }
    }
#endif
