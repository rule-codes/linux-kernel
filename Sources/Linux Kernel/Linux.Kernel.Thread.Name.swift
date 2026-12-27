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
        var bytes: [UInt8] = []
        bytes.reserveCapacity(count)
        for index in storage.indices where storage[index] != 0 { bytes.append(storage[index]) }
        return bytes
    }
}

extension Linux.Kernel.Thread.Name: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        for index in 0..<15 where lhs.storage[index] != rhs.storage[index] { return false }
        return true
    }
}

extension Linux.Kernel.Thread.Name: Hashable {
    public func hash(into hasher: inout Hasher) {
        for index in storage.indices { hasher.combine(storage[index]) }
    }
}

extension Linux.Kernel.Thread.Name: CustomStringConvertible {
    public var description: Swift::String {
        Swift::String(decoding: bytes, as: UTF8.self)
    }
}
