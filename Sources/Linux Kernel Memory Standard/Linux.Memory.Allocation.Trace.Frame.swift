public import Cardinal
public import Linux_Kernel

extension Linux.Memory.Allocation.Trace {

    public struct Frame: Equatable, Sendable {

        public let module: String

        public let symbol: String?

        public let offset: Cardinal

        public init(module: String, symbol: String?, offset: Cardinal) {
            self.module = module
            self.symbol = symbol
            self.offset = offset
        }
    }
}
