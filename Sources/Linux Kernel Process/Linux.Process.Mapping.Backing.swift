public import Path

extension Linux.Process.Mapping {

    public enum Backing: Sendable, Hashable {
        case file(Path)
        case deleted(Path)
        case region(Region)
    }
}

extension Linux.Process.Mapping.Backing {

    public init?(_ text: String) {
        self.init(utf8: text.utf8)
    }

    package init?(utf8 text: some Swift.Collection<UInt8>) {
        if text.first == UInt8(ascii: "["), text.suffix(1).isEqual(to: "]") {
            self = .region(Region(utf8: text))
            return
        }
        let suffix: StaticString = " (deleted)"
        let isDeleted = text.suffix(suffix.utf8CodeUnitCount).isEqual(to: suffix)
        let name = isDeleted ? text.dropLast(suffix.utf8CodeUnitCount) : text.dropFirst(0)
        guard !name.isEmpty, !name.contains(where: { $0 < 0x20 || $0 == 0x7F }) else { return nil }
        let path = unsafe Path(count: Cardinal(UInt(name.count))) { base in
            for (offset, byte) in name.enumerated() { unsafe (base + offset).initialize(to: byte) }
        }
        self = isDeleted ? .deleted(path) : .file(path)
    }
}
