extension Linux.Process.Transfer {

    @frozen public struct Bytes: Hashable, Sendable {
        public var read: Cardinal

        public var written: Cardinal

        public init(read: Cardinal, written: Cardinal) {
            self.read = read
            self.written = written
        }
    }
}
