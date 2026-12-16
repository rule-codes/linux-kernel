extension Linux {

    @frozen public struct Pressure: Sendable, Hashable {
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
        var some: Double?
        var full: Double?
        for (offset, line) in text.split(separator: "\n").enumerated() {
            let fields = line.split(separator: " ")
            guard let kind = fields.first, kind == "some" || kind == "full" else { continue }
            guard let field = fields.first(where: { $0.hasPrefix("avg10=") }), let value = Double(field.dropFirst(6)) else {
                throw .malformed(line: offset + 1)
            }
            if kind == "some" { some = value } else { full = value }
        }
        guard let some else { throw .malformed(line: 1) }
        self.init(some: some, full: full)
    }
}

#if os(Linux)

    extension Linux.Pressure {

        public init?(of resource: Resource) throws(Linux.Process.Error) {
            let text: Swift::String
            do throws(Linux.Process.Error) {
                text = try Linux.Process.text(at: "/proc/pressure/\(resource.rawValue)")
            } catch  where error == .missing || error == .forbidden {
                return nil
            }
            try self.init(parsing: text)
        }
    }

#endif
