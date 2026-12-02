#if os(Linux)
    public import Standard_Library_Extensions_Span

    public import Linux_Standard_Core
    public import Linux_Kernel_IO_Standard
    public import ISO_9945_Core
    import ISO_9945_Kernel_File
    import Binary

    extension Linux.Kernel.IO.Uring {

        public typealias Length = Space::Space.Magnitude<Space>.Value<UInt32>
    }

    extension Linux.Kernel.IO.Uring.Length {

        public static let zero: Self = .init(UInt32(0))

        public init(_ count: Int) {
            self.init(UInt32(clamping: count))
        }

        @unsafe
        public init(_ buffer: UnsafeRawBufferPointer) {
            self.init(UInt32(clamping: buffer.count))
        }

        @unsafe
        public init(_ buffer: UnsafeMutableRawBufferPointer) {
            self.init(UInt32(clamping: buffer.count))
        }

        public init(_ span: Swift::Span<UInt8>) {
            self.init(UInt32(clamping: span.count))
        }

        public init(_ span: borrowing Span<UInt8>.Mutable) {
            self.init(UInt32(clamping: span.count))
        }
    }

    extension Linux.Kernel.IO.Uring.Length {

        public init(_ size: ISO.`9945`.Kernel.File.Size) {
            if size.underlying > Int64(UInt32.max) {
                self.init(UInt32.max)
            } else if size.underlying < 0 {
                self.init(UInt32(0))
            } else {
                self.init(UInt32(size.underlying))
            }
        }
    }

#endif
