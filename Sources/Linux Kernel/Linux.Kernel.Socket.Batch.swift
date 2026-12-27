#if os(Linux)

    public import Cardinal
    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.Socket {

        @safe
        public struct Batch: ~Copyable {
            public let slots: Cardinal

            public let capacity: Cardinal

            public internal(set) var count: Cardinal

            internal let headers: UnsafeMutableBufferPointer<swift_mmsghdr>

            internal let datagrams: UnsafeMutableBufferPointer<swift_datagram>

            internal let storage: UnsafeMutableRawBufferPointer

            public init(slots: Cardinal, capacity: Cardinal) throws(Linux.Kernel.Socket.Batch.Error) {
                guard
                    let number = Int(exactly: slots), number <= Int(Int32.max),
                    let size = Int(exactly: capacity),
                    case (let bytes, false) = number.multipliedReportingOverflow(by: size)
                else { throw .size }
                self.slots = slots
                self.capacity = capacity
                self.count = 0
                unsafe headers = .allocate(capacity: number)
                unsafe datagrams = .allocate(capacity: number)
                unsafe storage = .allocate(byteCount: bytes, alignment: 1)
                unsafe headers.initialize(repeating: swift_mmsghdr())
                unsafe datagrams.initialize(repeating: swift_datagram())
                unsafe storage.initializeMemory(as: UInt8.self, repeating: 0)
            }

            deinit {
                unsafe headers.deallocate()
                unsafe datagrams.deallocate()
                unsafe storage.deallocate()
            }
        }
    }

    extension Linux.Kernel.Socket.Batch {

        internal func header(_ index: Int) -> UnsafeMutablePointer<swift_mmsghdr> {
            unsafe headers.baseAddress.unsafelyUnwrapped + index
        }

        internal func vector(_ index: Int) -> UnsafeMutablePointer<iovec> {
            unsafe datagram(index).pointer(to: \.vector).unsafelyUnwrapped
        }

        internal func address(_ index: Int) -> UnsafeMutableRawPointer {
            unsafe UnsafeMutableRawPointer(datagram(index).pointer(to: \.address).unsafelyUnwrapped)
        }

        internal func control(_ index: Int) -> UnsafeMutableRawPointer {
            unsafe UnsafeMutableRawPointer(datagram(index).pointer(to: \.control).unsafelyUnwrapped)
        }

        private func datagram(_ index: Int) -> UnsafeMutablePointer<swift_datagram> {
            unsafe datagrams.baseAddress.unsafelyUnwrapped + index
        }

        internal func reset(_ index: Int) {
            let size = Int(bitPattern: capacity)
            let vector = unsafe vector(index)
            unsafe vector.pointee.iov_base = storage.baseAddress.map { unsafe $0 + index &* size }
            unsafe vector.pointee.iov_len = size
            var header = unsafe msghdr()
            unsafe header.msg_iov = vector
            unsafe header.msg_iovlen = 1
            unsafe self.header(index).pointee = swift_mmsghdr(header: header, length: 0)
        }

        internal func position(_ index: Cardinal) throws(Linux.Kernel.Socket.Batch.Error) -> Int {
            guard index < count else { throw .index }
            return Int(bitPattern: index)
        }

        public mutating func removeAll() {
            count = 0
        }
    }

#endif
