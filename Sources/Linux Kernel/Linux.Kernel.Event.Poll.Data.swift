#if os(Linux)

    public import ISO_9945
    import Error

    extension Linux.Kernel.Event.Poll {

        public typealias Data = Tagged<Linux.Kernel.Event.Poll, UInt64>
    }

    extension Linux.Kernel.Event.Poll.Data {

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: The epoll data word is an opaque token that carries the caller's pointer, so a pointer is the point of the declaration.
        public init(_ pointer: UnsafeRawPointer) {
            self.init(_unchecked: UInt64(UInt(bitPattern: pointer)))
        }

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: The epoll data word is an opaque token that carries the caller's pointer, so a pointer is the point of the declaration.
        public init<T>(pointer: UnsafePointer<T>) {
            self.init(_unchecked: UInt64(UInt(bitPattern: pointer)))
        }

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: The epoll data word is an opaque token that carries the caller's pointer, so a pointer is the point of the declaration.
        public init<T>(pointer: UnsafeMutablePointer<T>) {
            self.init(_unchecked: UInt64(UInt(bitPattern: pointer)))
        }
    }

    extension Linux.Kernel.Event.Poll.Data {

        public static let zero: Self = .init(_unchecked: 0)
    }

#endif
