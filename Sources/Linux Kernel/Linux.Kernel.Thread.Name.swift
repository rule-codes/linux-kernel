extension Linux.Kernel.Thread {

    @frozen public struct Name {

        @usableFromInline internal var storage: InlineArray<15, UInt8>

        public let count: Int

        @usableFromInline internal init(storage: InlineArray<15, UInt8>, count: Int) {
            self.storage = storage
            self.count = count
        }

        @inlinable public init(_ bytes: some Swift.Sequence<UInt8>) throws(Linux.Kernel.Thread.Name.Error) {
            var storage = InlineArray<15, UInt8>(repeating: 0)
            var count = 0
            for byte in bytes {
                guard byte != 0 else { throw .terminator(at: count) }
                if count < Self.capacity { storage[count] = byte }
                count += 1
            }
            guard count <= Self.capacity else { throw .length(count) }
            self.init(storage: storage, count: count)
        }

        public init(_ string: Swift::String) throws(Linux.Kernel.Thread.Name.Error) {
            try self.init(string.utf8)
        }
    }
}

extension Linux.Kernel.Thread.Name {

    public static var capacity: Int { 15 }

    public var bytes: [UInt8] {
        (0..<count).map { storage[$0] }
    }
}

extension Linux.Kernel.Thread.Name: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.count == rhs.count && (0..<lhs.count).allSatisfy { lhs.storage[$0] == rhs.storage[$0] }
    }
}

extension Linux.Kernel.Thread.Name: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(count)
        for index in 0..<count { hasher.combine(storage[index]) }
    }
}

extension Linux.Kernel.Thread.Name: CustomStringConvertible {
    public var description: Swift::String {
        Swift::String(decoding: bytes, as: UTF8.self)
    }
}
