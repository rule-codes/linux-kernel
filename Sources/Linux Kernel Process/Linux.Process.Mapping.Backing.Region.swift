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
        self.init(utf8: text.utf8)
    }

    package init(utf8 text: some Swift.Collection<UInt8>) {
        self =
            if text.isEqual(to: "[heap]") {
                .heap
            } else if text.isEqual(to: "[stack]") {
                .stack
            } else if text.isEqual(to: "[vdso]") {
                .vdso
            } else if text.isEqual(to: "[vvar]") {
                .vvar
            } else if text.isEqual(to: "[vsyscall]") {
                .vsyscall
            } else if text.isPrefixed(by: "[anon:"), text.suffix(1).isEqual(to: "]") {
                .anonymous(name: String(decoding: text.dropFirst(6).dropLast(), as: UTF8.self))
            } else {
                .other(String(decoding: text, as: UTF8.self))
            }
    }
}
