extension Linux.Process.Mapping {

    @frozen public struct Device: Sendable, Hashable {
        public var major: UInt32
        public var minor: UInt32

        public init(major: UInt32, minor: UInt32) {
            self.major = major
            self.minor = minor
        }
    }
}

extension Linux.Process.Mapping.Device {

    public init?(_ text: some StringProtocol) {
        self.init(utf8: text.utf8)
    }

    package init?(utf8 text: some Swift.Collection<UInt8>) {
        var rest = text[...]
        let first = rest.part(before: UInt8(ascii: ":"))
        guard let major = UInt32(digits: first, radix: 16), let minor = UInt32(digits: rest, radix: 16) else { return nil }
        self.init(major: major, minor: minor)
    }
}
