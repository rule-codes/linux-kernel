#if os(Linux)

    public import ISO_9945
    public import ISO_9945_Kernel_Socket_Address
    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.Socket.Virtual {

        public struct Address: Sendable, Equatable, Hashable {
            public var context: Context

            public var port: Port

            public init(context: Context, port: Port) {
                self.context = context
                self.port = port
            }
        }
    }

    extension Linux.Kernel.Socket.Virtual.Address {

        public static var size: ISO.`9945`.Kernel.Socket.Address.Length {
            ISO.`9945`.Kernel.Socket.Address.Length(UInt(MemoryLayout<sockaddr_vm>.size))
        }

        public var storage: ISO.`9945`.Kernel.Socket.Address.Storage {
            var value = sockaddr_vm()
            value.svm_family = sa_family_t(truncatingIfNeeded: AF_VSOCK)
            value.svm_cid = UInt32(context)
            value.svm_port = UInt32(port)
            var result = ISO.`9945`.Kernel.Socket.Address.Storage()
            unsafe result.withUnsafeMutableBytes { destination, _ in
                unsafe destination.storeBytes(of: value, as: sockaddr_vm.self)
            }
            return result
        }

        public init?(_ storage: ISO.`9945`.Kernel.Socket.Address.Storage) {
            guard storage.family == .virtual else { return nil }
            let value = unsafe storage.withUnsafeBytes { source, _ in
                unsafe source.load(as: sockaddr_vm.self)
            }
            self.init(
                context: Linux.Kernel.Socket.Virtual.Context(rawValue: value.svm_cid),
                port: Linux.Kernel.Socket.Virtual.Port(rawValue: value.svm_port)
            )
        }
    }

#endif
