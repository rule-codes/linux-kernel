#if os(Linux)
    public import Standard_Library_Extensions_Span

    public import ISO_9945
    import ISO_9945_Kernel_File
    import Binary

    extension Linux.Kernel.IO.Uring {

        public typealias Length = Space::Space.Magnitude<Space>.Value<UInt32>
    }

    extension Linux.Kernel.IO.Uring.Length {

        public static let zero: Self = .init(UInt32(0))

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: The kernel interface takes the caller's memory as a pointer, so a pointer is the point of the declaration.
        public init(_ buffer: UnsafeRawBufferPointer) {
            self.init(UInt32(clamping: buffer.count))
        }

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: The kernel interface takes the caller's memory as a pointer, so a pointer is the point of the declaration.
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
