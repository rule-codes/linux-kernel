public import Cardinal
public import Linux_Kernel
public import Path
import Product_Macro

extension Linux.Kernel.Memory.Allocation.Trace {

    @Memberwise
    public struct Frame: Equatable, Sendable {

        public let module: String

        public let symbol: String?

        public let offset: Cardinal

        @Default(nil)
        public let file: Path?

        @Default(nil)
        public let line: Cardinal?
    }
}

extension Linux.Kernel.Memory.Allocation.Trace.Frame: Swift.Hashable {}
