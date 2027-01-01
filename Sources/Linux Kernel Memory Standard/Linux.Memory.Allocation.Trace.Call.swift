public import Cardinal
public import Linux_Kernel

extension Linux.Memory.Allocation.Trace {

    public struct Call: Equatable, Sendable {

        public let addresses: [UInt]

        public let bytes: Cardinal

        public init(addresses: [UInt], bytes: Cardinal) {
            self.addresses = addresses
            self.bytes = bytes
        }
    }
}

extension Linux.Memory.Allocation.Trace.Call: Swift.Hashable {}
