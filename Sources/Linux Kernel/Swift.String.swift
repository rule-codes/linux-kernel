#if os(Linux)

    internal import Error

    extension Swift::String {

        internal init(_ failure: Swift::String, code: Error::Error.Code) {
            let code = code.description
            self.init()
            reserveCapacity(failure.utf8.count + code.utf8.count + 3)
            append(failure)
            append(" (")
            append(code)
            append(")")
        }
    }

#endif
