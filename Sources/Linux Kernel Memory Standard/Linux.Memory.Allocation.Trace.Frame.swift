public import Cardinal
public import Linux_Kernel

extension Linux.Memory.Allocation.Trace {

    public struct Frame: Equatable, Sendable {

        public let module: String

        public let symbol: String?

        public let offset: Cardinal

        public let file: String?

        public let line: Cardinal?

        public init(module: String, symbol: String?, offset: Cardinal, file: String? = nil, line: Cardinal? = nil) {
            self.module = module
            self.symbol = symbol
            self.offset = offset
            self.file = file
            self.line = line
        }
    }
}
