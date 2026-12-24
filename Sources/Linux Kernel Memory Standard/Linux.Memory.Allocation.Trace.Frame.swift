public import Cardinal
public import Linux_Kernel
public import Path

extension Linux.Memory.Allocation.Trace {

    public struct Frame: Equatable, Sendable {

        public let module: String

        public let symbol: String?

        public let offset: Cardinal

        public let file: Path?

        public let line: Cardinal?

        public init(module: String, symbol: String?, offset: Cardinal, file: Path? = nil, line: Cardinal? = nil) {
            self.module = module
            self.symbol = symbol
            self.offset = offset
            self.file = file
            self.line = line
        }
    }
}
