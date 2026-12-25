#if os(Linux)

    public import ISO_9945_Kernel_Socket_Address
    import ISO_9945_Kernel_Socket
    import Error
    public import Memory
    public import ISO_9945_Kernel_File
    public import ISO_9945_Kernel_Process
    @_spi(Syscall) public import ISO_9945

    internal import ISO_9945_C_Library

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.IO.Uring.Submission.Queue {

        // swift-linter:disable:next unfrozen public type
        // REASON: Its stored C value comes from an internal import, which a frozen struct cannot name.
        public struct Entry: ~Copyable {

            internal var cValue: io_uring_sqe

            public init() {
                self.cValue = io_uring_sqe()
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry {

        public init(bytes: InlineArray<64, UInt8>) {
            self.init()
            withUnsafeMutableBytes(of: &cValue) { destination in
                bytes.span.withUnsafeBufferPointer { source in
                    unsafe destination.copyBytes(from: source)
                }
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry {

        public var opcode: Linux.Kernel.IO.Uring.Opcode {
            get { Linux.Kernel.IO.Uring.Opcode(rawValue: cValue.opcode) }
            set { cValue.opcode = .init(newValue) }
        }

        public var flags: Options {
            get { Options(rawValue: cValue.flags) }
            set { cValue.flags = .init(newValue) }
        }

        @usableFromInline
        internal var opFlags: Int32 {
            get { Int32(bitPattern: cValue.rw_flags) }
            set { cValue.rw_flags = UInt32(bitPattern: newValue) }
        }

        public var priority: Linux.Kernel.IO.Priority {
            get { Linux.Kernel.IO.Priority(rawValue: cValue.ioprio) }
            set { cValue.ioprio = .init(newValue) }
        }

        @usableFromInline
        internal mutating func setTransferOptions(_ newValue: Linux.Kernel.IO.Uring.Socket.Transfer.Options) {
            cValue.ioprio = .init(newValue)
        }

        @usableFromInline
        internal mutating func setAcceptOptions(_ newValue: Linux.Kernel.IO.Uring.Accept.Options) {
            cValue.ioprio = UInt16(truncatingIfNeeded: UInt32(newValue))
        }

        public var offset: Linux.Kernel.IO.Uring.Offset {
            get { Linux.Kernel.IO.Uring.Offset(cValue.off) }
            set { cValue.off = newValue.underlying }
        }

        @usableFromInline
        internal var addr: UInt64 {
            get { cValue.addr }
            set { cValue.addr = newValue }
        }

        public var len: Linux.Kernel.IO.Uring.Length {
            get { Linux.Kernel.IO.Uring.Length(cValue.len) }
            set { cValue.len = newValue.underlying }
        }

        public var data: Linux.Kernel.IO.Uring.Operation.Data {
            get { Linux.Kernel.IO.Uring.Operation.Data(_unchecked: cValue.user_data) }
            set { cValue.user_data = newValue.underlying }
        }

        public var personality: Linux.Kernel.IO.Uring.Personality.ID {
            get { Linux.Kernel.IO.Uring.Personality.ID(_unchecked: cValue.personality) }
            set { cValue.personality = newValue.underlying }
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry {

        @usableFromInline
        internal mutating func setAtFlags(_ newValue: ISO.`9945`.Kernel.File.At.Options) {
            cValue.rw_flags = UInt32(bitPattern: newValue)
        }

        @usableFromInline
        internal mutating func setFileAdvice(_ newValue: ISO.`9945`.Kernel.File.Advice) {
            cValue.rw_flags = .init(newValue)
        }

        @usableFromInline
        internal mutating func setMemoryAdvice(_ newValue: Memory.Map.Advice) {
            cValue.rw_flags = UInt32(bitPattern: Int32(newValue))
        }

        @usableFromInline
        internal mutating func setSyncRangeFlags(_ newValue: Linux.Kernel.File.Sync.Range.Options) {
            cValue.rw_flags = .init(newValue)
        }

        @usableFromInline
        internal mutating func setPipeCreateFlags(_ newValue: Linux.Kernel.Pipe.Options) {
            cValue.rw_flags = UInt32(bitPattern: newValue)
        }

        @usableFromInline
        internal mutating func setInstallFlags(_ newValue: Linux.Kernel.IO.Uring.Fixed.Install.Options) {
            cValue.rw_flags = .init(newValue)
        }

        @usableFromInline
        internal mutating func setFilePermissions(_ newValue: ISO.`9945`.Kernel.File.Permissions) {
            cValue.len = UInt32(UInt16(newValue))
        }

        @usableFromInline
        internal mutating func setShutdownMode(_ newValue: Linux.Kernel.Socket.Shutdown.Mode) {
            cValue.len = UInt32(bitPattern: newValue)
        }

        @usableFromInline
        internal mutating func setListenBacklog(_ newValue: Int32) {
            cValue.off = UInt64(UInt32(bitPattern: newValue))
        }

        @usableFromInline
        internal mutating func setAddressLength(_ newValue: UInt32) {
            cValue.off = UInt64(newValue)
        }

        @usableFromInline
        internal mutating func setMessageFlags(_ newValue: ISO.`9945`.Kernel.Socket.Message.Options) {
            cValue.rw_flags = UInt32(bitPattern: newValue)
        }

        @usableFromInline
        internal mutating func setAcceptFlags(_ newValue: ISO.`9945`.Kernel.Socket.Options) {
            cValue.rw_flags = UInt32(bitPattern: newValue)
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry {

        @usableFromInline
        internal static let fsyncDatasync: Int32 = Int32(IORING_FSYNC_DATASYNC)

        @usableFromInline
        internal mutating func setFd(_ newValue: Int32) {
            cValue.fd = newValue
        }

        @usableFromInline
        internal mutating func setFileSlot(_ newValue: UInt32) {
            cValue.file_index = newValue + 1
        }

        @usableFromInline
        internal mutating func setRawLength(_ newValue: UInt32) {
            cValue.len = newValue
        }

        @usableFromInline
        internal mutating func setRawOffset(_ newValue: UInt64) {
            cValue.off = newValue
        }

        @usableFromInline
        internal mutating func setBufferIndex(_ newValue: Linux.Kernel.IO.Uring.Buffer.Index) {
            cValue.buf_index = .init(newValue)
        }

        @usableFromInline
        internal mutating func setBufferGroup(_ newValue: Linux.Kernel.IO.Uring.Buffer.Group) {
            cValue.buf_group = .init(newValue)
        }

        @usableFromInline
        internal mutating func setSpliceSource(_ descriptor: borrowing ISO.`9945`.Kernel.Descriptor) {
            cValue.splice_fd_in = descriptor._rawValue
        }

        @usableFromInline
        internal mutating func setEpollDescriptor(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) {
            cValue.off = UInt64(UInt32(bitPattern: descriptor._rawValue))
        }

        @usableFromInline
        internal mutating func setAddr3(_ newValue: UInt64) {
            withUnsafeMutablePointer(to: &cValue) { unsafe swift_io_uring_sqe_set_addr3($0, newValue) }
        }

        @usableFromInline
        internal var commandOpcode: UInt32 {
            get { withUnsafePointer(to: cValue) { unsafe swift_io_uring_sqe_get_cmd_op($0) } }
            set {
                withUnsafeMutablePointer(to: &cValue) {
                    unsafe swift_io_uring_sqe_set_cmd_op($0, newValue)
                }
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry {

        @usableFromInline
        internal mutating func setSpliceFlags(_ newValue: Linux.Kernel.Pipe.Splice.Options) {
            cValue.rw_flags = .init(newValue)
        }

        @usableFromInline
        internal mutating func setRenameFlags(_ newValue: Linux.Kernel.File.Rename.Options) {
            cValue.rw_flags = .init(newValue)
        }

        @usableFromInline
        internal mutating func setMessageRingFlags(_ newValue: Linux.Kernel.IO.Uring.Message.Options) {
            cValue.rw_flags = .init(newValue)
        }

        @usableFromInline
        internal mutating func setFutexFlags(_ newValue: Linux.Kernel.Futex.Options) {
            cValue.rw_flags = .init(newValue)
        }

        @usableFromInline
        internal mutating func setXattrDisposition(
            _ disposition: Linux.Kernel.IO.Uring.File.Xattr.Disposition
        ) {
            cValue.rw_flags = disposition.rawBits
        }

        @usableFromInline
        internal mutating func setWaitidFlags(_ newValue: Linux.Kernel.IO.Uring.Wait.Options) {
            cValue.rw_flags = .init(newValue)
        }

        @usableFromInline
        internal mutating func setPollEvents(_ newValue: Linux.Kernel.Event.Poll.Events) {
            cValue.poll32_events = .init(newValue)
        }

        @usableFromInline
        internal mutating func setPollOptions(_ newValue: Linux.Kernel.IO.Uring.Poll.Options) {
            cValue.len = .init(newValue)
        }

        @usableFromInline
        internal mutating func setWaitidKind(_ newValue: ISO.`9945`.Kernel.Process.Wait.Kind) {
            cValue.len = UInt32(bitPattern: newValue)
        }

        @usableFromInline
        internal mutating func setWaitidOptions(_ newValue: ISO.`9945`.Kernel.Process.Wait.Options) {
            cValue.file_index = UInt32(bitPattern: newValue)
        }

        @usableFromInline
        internal mutating func setEpollOperation(_ newValue: Linux.Kernel.Event.Poll.Operation) {
            cValue.len = UInt32(bitPattern: newValue)
        }

        @usableFromInline
        internal mutating func setEpollMaxEvents(_ newValue: Int32) {
            cValue.len = UInt32(bitPattern: newValue)
        }

        @usableFromInline
        internal mutating func setSocketDomain(_ newValue: ISO.`9945`.Kernel.Socket.Address.Family) {
            cValue.fd = .init(newValue)
        }

        @usableFromInline
        internal mutating func setSocketKind(_ newValue: ISO.`9945`.Kernel.Socket.Kind) {
            cValue.off = UInt64(UInt32(bitPattern: newValue))
        }

        @usableFromInline
        internal mutating func setSocketProtocol(_ newValue: Linux.Kernel.Socket.`Protocol`) {
            cValue.len = UInt32(bitPattern: newValue)
        }

        @usableFromInline
        internal mutating func setSocketFlags(_ newValue: ISO.`9945`.Kernel.Socket.Options) {
            cValue.rw_flags = UInt32(bitPattern: newValue)
        }

        @usableFromInline
        internal mutating func configureTimeout(
            clock: Linux.Kernel.IO.Uring.Clock,
            options: Linux.Kernel.IO.Uring.Timeout.Options = []
        ) {
            cValue.rw_flags = clock.timeoutBits | UInt32(options)
        }

        @usableFromInline
        internal mutating func setWaitidProcess(_ id: ISO.`9945`.Kernel.Process.ID) {
            cValue.fd = Int32(id)
        }

        @usableFromInline @unsafe
        internal mutating func setAddr(_ pointer: UnsafeRawPointer?) {
            cValue.addr = UInt64(UInt(bitPattern: pointer))
        }

        @usableFromInline
        internal mutating func setAddr(_ data: Linux.Kernel.IO.Uring.Operation.Data) {
            cValue.addr = data.underlying
        }

        @usableFromInline @unsafe
        internal mutating func setOffset(_ pointer: UnsafeRawPointer?) {
            cValue.off = UInt64(UInt(bitPattern: pointer))
        }

        @usableFromInline @unsafe
        internal mutating func setAddr3(_ pointer: UnsafeRawPointer) {
            let raw = UInt64(UInt(bitPattern: pointer))
            withUnsafeMutablePointer(to: &cValue) { unsafe swift_io_uring_sqe_set_addr3($0, raw) }
        }

        @usableFromInline
        internal mutating func setMessageValue(_ newValue: UInt32) {
            cValue.len = newValue
        }

        @usableFromInline
        internal mutating func setMessageRingFd(_ newValue: Int32) {
            cValue.fd = newValue
        }

        @usableFromInline
        internal mutating func setMessageTarget(_ data: Linux.Kernel.IO.Uring.Operation.Data) {
            cValue.off = data.underlying
        }

        @usableFromInline
        internal mutating func setBufferCount(_ newValue: Int32) {
            cValue.fd = newValue
        }

        @usableFromInline
        internal mutating func setBufferStartID(_ newValue: UInt16) {
            cValue.off = UInt64(newValue)
        }
    }

#endif
