extension Linux.Process.Mapping {

    /// The `dev` field: the major and minor number of the device, written `major:minor` in hexadecimal.
    public struct Device: Sendable, Hashable {
        public var major: UInt32
        public var minor: UInt32

        public init(major: UInt32, minor: UInt32) {
            self.major = major
            self.minor = minor
        }
    }
}

extension Linux.Process.Mapping.Device {

    /// Parses the field, such as `fd:01`.
    public init?(_ text: some StringProtocol) {
        let parts = text.split(separator: ":", omittingEmptySubsequences: false)
        guard
            parts.count == 2,
            let major = UInt32(parts[0], radix: 16),
            let minor = UInt32(parts[1], radix: 16)
        else { return nil }
        self.init(major: major, minor: minor)
    }
}
