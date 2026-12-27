#if os(Linux)

    public import ISO_9945
    import ISO_9945_Kernel_File
    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.File.Open {

        // swift-linter:disable:next unfrozen public type
        // REASON: Its stored C value comes from an internal import, which a frozen struct cannot name.
        public struct How: Sendable {
            internal var cValue: open_how

            public init(
                access: ISO.`9945`.Kernel.File.Open.Access = .readOnly,
                mode: ISO.`9945`.Kernel.File.Permissions = .none,
                resolve: Linux.Kernel.File.Open.Resolve = [],
                options: ISO.`9945`.Kernel.File.Open.Options = []
            ) {
                self.cValue = open_how()
                self.cValue.flags = UInt64(UInt32(bitPattern: access.rawValue | options.rawValue))
                self.cValue.mode = UInt64(mode.rawValue)
                self.cValue.resolve = resolve.rawValue
            }
        }
    }

    extension Linux.Kernel.File.Open.How {

        public var access: ISO.`9945`.Kernel.File.Open.Access {
            get {
                switch cValue.flags & 0x3 {
                case 1: .writeOnly
                case 2: .readWrite
                default: .readOnly
                }
            }
            set {
                cValue.flags = (cValue.flags & ~0x3) | UInt64(UInt32(bitPattern: Int32(newValue)))
            }
        }

        public var options: ISO.`9945`.Kernel.File.Open.Options {
            get { ISO.`9945`.Kernel.File.Open.Options(rawValue: Int32(truncatingIfNeeded: cValue.flags & ~0x3)) }
            set {
                cValue.flags = UInt64(UInt32(bitPattern: Int32(newValue))) | (cValue.flags & 0x3)
            }
        }

        public var mode: ISO.`9945`.Kernel.File.Permissions {
            get { ISO.`9945`.Kernel.File.Permissions(rawValue: UInt16(truncatingIfNeeded: cValue.mode)) }
            set { cValue.mode = UInt64(UInt16(newValue)) }
        }

        public var resolve: Linux.Kernel.File.Open.Resolve {
            get { Linux.Kernel.File.Open.Resolve(rawValue: cValue.resolve) }
            set { cValue.resolve = .init(newValue) }
        }
    }

#endif
