public import ISO_9945_Kernel_File
public import Path

extension Linux {

    public struct Mount: Sendable, Hashable {

        public var id: UInt64

        public var parent: UInt64

        public var device: ISO.`9945`.Kernel.Device

        public var root: Path

        public var point: Path

        public var options: [Swift::String]

        public var tags: [Swift::String]

        public var kind: Swift::String

        public var source: Swift::String

        public var superblock: [Swift::String]

        public init(
            id: UInt64,
            parent: UInt64,
            device: ISO.`9945`.Kernel.Device,
            root: Path,
            point: Path,
            options: [Swift::String],
            tags: [Swift::String] = [],
            kind: Swift::String,
            source: Swift::String,
            superblock: [Swift::String]
        ) {
            self.id = id
            self.parent = parent
            self.device = device
            self.root = root
            self.point = point
            self.options = options
            self.tags = tags
            self.kind = kind
            self.source = source
            self.superblock = superblock
        }
    }
}

extension Linux.Mount {

    public var isReadOnly: Bool { options.contains("ro") || superblock.contains("ro") }
}

extension Linux.Mount {

    public init?(_ line: some StringProtocol) {
        self.init(utf8: line.utf8)
    }

    package init?(utf8 line: some Swift.Collection<UInt8>) {
        let space = UInt8(ascii: " ")
        var rest = line.dropFirst(0)
        guard
            let id = UInt64(digits: rest.part(before: space)),
            let parent = UInt64(digits: rest.part(before: space))
        else { return nil }
        var numbers = rest.part(before: space)
        guard
            let major = UInt32(digits: numbers.part(before: UInt8(ascii: ":"))),
            let minor = UInt32(digits: numbers),
            let root = Path(escaped: rest.part(before: space)),
            let point = Path(escaped: rest.part(before: space))
        else { return nil }
        let options = rest.part(before: space)
        var tags: [Swift::String] = []
        var tag = rest.part(before: space)
        while !tag.isEqual(to: "-") {
            guard !rest.isEmpty else { return nil }
            if !tag.isEmpty { tags.append(Swift::String(decoding: tag, as: UTF8.self)) }
            tag = rest.part(before: space)
        }
        let kind = rest.part(before: space)
        let source = rest.part(before: space)
        guard !options.isEmpty, !kind.isEmpty, !rest.isEmpty else { return nil }
        self.init(
            id: id,
            parent: parent,
            device: ISO.`9945`.Kernel.Device(major: .init(rawValue: major), minor: .init(rawValue: minor)),
            root: root,
            point: point,
            options: Self.list(options),
            tags: tags,
            kind: Self.text(kind),
            source: Self.text(source),
            superblock: Self.list(rest)
        )
    }

    private static func list(_ field: some Swift.Collection<UInt8>) -> [Swift::String] {
        field.split(separator: UInt8(ascii: ",")).map { text($0) }
    }

    private static func text(_ field: some Swift.Collection<UInt8>) -> Swift::String {
        Swift::String(decoding: field.unescaped(), as: UTF8.self)
    }
}

extension Path {

    fileprivate init?(escaped field: some Swift.Collection<UInt8>) {
        let bytes = field.unescaped()
        guard !bytes.isEmpty, !bytes.contains(0) else { return nil }
        self.init(bytes.span)
    }
}

extension Swift::Collection where Element == UInt8 {

    fileprivate func unescaped() -> [UInt8] {
        var bytes: [UInt8] = []
        bytes.reserveCapacity(count)
        var rest = dropFirst(0)
        while let byte = rest.popFirst() {
            let digits = rest.prefix(3)
            if byte == UInt8(ascii: "\\"), digits.count == 3, let value = UInt8(digits: digits, radix: 8) {
                bytes.append(value)
                rest = rest.dropFirst(3)
            } else {
                bytes.append(byte)
            }
        }
        return bytes
    }
}
