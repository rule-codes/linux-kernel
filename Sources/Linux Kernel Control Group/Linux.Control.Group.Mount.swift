extension Linux.Control.Group {

    package struct Mount: Sendable, Hashable {
        package var isUnified: Bool

        package var controllers: [Swift::String]

        package var root: Swift::String

        package var point: Swift::String

        package init(isUnified: Bool, controllers: [Swift::String], root: Swift::String, point: Swift::String) {
            self.isUnified = isUnified
            self.controllers = controllers
            self.root = root
            self.point = point
        }
    }
}

extension Linux.Control.Group.Mount {

    package init?(_ line: some StringProtocol) {
        let fields = line.split(separator: " ")
        guard fields.count >= 10, let separator = fields[6...].firstIndex(of: "-"),
            fields.count > separator + 3
        else { return nil }
        let kind = fields[separator + 1]
        guard kind == "cgroup" || kind == "cgroup2" else { return nil }
        self.init(
            isUnified: kind == "cgroup2",
            controllers: fields[separator + 3].split(separator: ",").map { Swift::String($0) },
            root: Self.unescaped(fields[3]),
            point: Self.unescaped(fields[4])
        )
    }

    package static func all(parsing text: some StringProtocol) -> [Self] {
        text.split(separator: "\n").compactMap { Self($0) }
    }

    private static func unescaped(_ field: some StringProtocol) -> Swift::String {
        var bytes: [UInt8] = []
        var rest = field.utf8.dropFirst(0)
        while let byte = rest.first {
            let digits = rest.dropFirst().prefix(3)
            if byte == UInt8(ascii: "\\"), digits.count == 3,
                let value = UInt8(Swift::String(decoding: digits, as: UTF8.self), radix: 8)
            {
                bytes.append(value)
                rest = rest.dropFirst(4)
            } else {
                bytes.append(byte)
                rest = rest.dropFirst()
            }
        }
        return Swift::String(decoding: bytes, as: UTF8.self)
    }
}
