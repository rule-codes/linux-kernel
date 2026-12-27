extension Linux {

    @frozen public struct Pressure: Hashable {
        public var some: Double

        public var full: Double?

        public init(some: Double, full: Double?) {
            self.some = some
            self.full = full
        }
    }
}

extension Linux.Pressure {

    public init(parsing text: some StringProtocol) throws(Linux.Process.Error) {
        try self.init(utf8: text.utf8)
    }

    private init(utf8 text: some Swift.Collection<UInt8>) throws(Linux.Process.Error) {
        var some: Double?
        var full: Double?
        var rest = text.dropFirst(0)
        var number = 0
        while !rest.isEmpty {
            var line = rest.part(before: UInt8(ascii: "\n"))
            number += 1
            guard let kind = line.field() else { continue }
            let isSome = kind.isEqual(to: "some")
            guard isSome || kind.isEqual(to: "full") else { continue }
            var average: Double?
            while average == nil, let field = line.field() {
                guard field.isPrefixed(by: "avg10=") else { continue }
                average = Double(Swift::String(decoding: field.dropFirst(6), as: UTF8.self))
                if average == nil { break }
            }
            guard let average else { throw .malformed(line: number) }
            if isSome { some = average } else { full = average }
        }
        guard let some else { throw .malformed(line: 1) }
        self.init(some: some, full: full)
    }
}

#if os(Linux)

    extension Linux.Pressure {

        public init?(of resource: Resource) throws(Linux.Process.Error) {
            let path = Linux.Process.path("/proc/pressure/", resource.rawValue)
            try self.init(at: path.view)
        }

        internal init?(at path: borrowing Path.Borrowed) throws(Linux.Process.Error) {
            do throws(Linux.Process.Error) {
                self = try unsafe Linux.Process.read(at: path) { bytes throws(Linux.Process.Error) in
                    try unsafe Self(utf8: bytes)
                }
            } catch {
                switch error {
                case .missing, .forbidden: return nil
                default: throw error
                }
            }
        }
    }

#endif
