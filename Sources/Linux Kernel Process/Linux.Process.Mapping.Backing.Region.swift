extension Linux.Process.Mapping.Backing {

    public enum Region: Sendable, Hashable {
        case heap
        case stack
        case vdso
        case vvar
        case vsyscall
        case anonymous(name: String)
        case other(String)
    }
}

extension Linux.Process.Mapping.Backing.Region {

    public init(_ text: some StringProtocol) {
        switch text {
        case "[heap]": self = .heap
        case "[stack]": self = .stack
        case "[vdso]": self = .vdso
        case "[vvar]": self = .vvar
        case "[vsyscall]": self = .vsyscall

        default:
            self =
                if text.hasPrefix("[anon:"), text.hasSuffix("]") {
                    .anonymous(name: String(text.dropFirst(6).dropLast()))
                } else {
                    .other(String(text))
                }
        }
    }
}
