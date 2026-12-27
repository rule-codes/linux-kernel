#if os(Linux)

    public import ISO_9945_Kernel_Process
    public import ISO_9945_Kernel_Socket_Address
    public import ISO_9945_Kernel_Socket
    import Error
    public import Memory
    public import ISO_9945_Kernel_File
    public import ISO_9945_Kernel_Signal
    public import ISO_9945

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry {

        @inlinable
        public mutating func nop(data: Linux.Kernel.IO.Uring.Operation.Data) {
            self = .init()
            self.opcode = .nop
            self.data = data
        }

        @inlinable @unsafe
        public mutating func read(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            buffer: UnsafeMutableRawPointer,
            length: Linux.Kernel.IO.Uring.Length,
            offset: Linux.Kernel.IO.Uring.Offset,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .read.standard
            target.apply(to: &self)
            unsafe self.setAddr(buffer)
            self.len = length
            self.offset = offset
            self.data = data
        }

        @inlinable @unsafe
        public mutating func write(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            buffer: UnsafeRawPointer,
            length: Linux.Kernel.IO.Uring.Length,
            offset: Linux.Kernel.IO.Uring.Offset,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .write.standard
            target.apply(to: &self)
            unsafe self.setAddr(buffer)
            self.len = length
            self.offset = offset
            self.data = data
        }

        @inlinable
        public mutating func cancel(
            target: Linux.Kernel.IO.Uring.Operation.Data,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .cancel.async
            self.setAddr(target)
            self.data = data
        }

        @inlinable
        public mutating func fsync(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            scope: Linux.Kernel.IO.Uring.Sync.Scope,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .sync.file.standard
            target.apply(to: &self)
            if scope == .data {
                self.opFlags = Self.fsyncDatasync
            }
            self.data = data
        }

        @inlinable
        public mutating func close(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .close
            target.apply(to: &self)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func accept(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            addr: UnsafeMutablePointer<ISO.`9945`.Kernel.Socket.Address.Storage>?,
            length: UnsafeMutablePointer<UInt32>?,
            delivery: Linux.Kernel.IO.Uring.Delivery = .single,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: ISO.`9945`.Kernel.Socket.Options
        ) {
            self = .init()
            self.opcode = .socket.accept
            target.apply(to: &self)
            unsafe self.setAddr(addr)
            unsafe self.setOffset(length)
            self.setAcceptFlags(flags)
            if delivery == .multishot { self.setAcceptOptions(.multishot) }
            self.data = data
        }

        @inlinable @unsafe
        public mutating func connect(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            address: UnsafePointer<ISO.`9945`.Kernel.Socket.Address.Storage>,
            length: UInt32,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .socket.connect
            target.apply(to: &self)
            unsafe self.setAddr(address)
            self.offset = Linux.Kernel.IO.Uring.Offset(UInt64(length))
            self.data = data
        }

        @inlinable @unsafe
        public mutating func send(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            buffer: UnsafeRawPointer,
            length: Linux.Kernel.IO.Uring.Length,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: ISO.`9945`.Kernel.Socket.Message.Options
        ) {
            self = .init()
            self.opcode = .socket.send
            target.apply(to: &self)
            unsafe self.setAddr(buffer)
            self.len = length
            self.setMessageFlags(flags)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func recv(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            buffer: UnsafeMutableRawPointer,
            length: Linux.Kernel.IO.Uring.Length,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: ISO.`9945`.Kernel.Socket.Message.Options
        ) {
            self = .init()
            self.opcode = .socket.receive
            target.apply(to: &self)
            unsafe self.setAddr(buffer)
            self.len = length
            self.setMessageFlags(flags)
            self.data = data
        }

        @inlinable
        public mutating func recv(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            length: Linux.Kernel.IO.Uring.Length,
            bufferGroup: Linux.Kernel.IO.Uring.Buffer.Group,
            delivery: Linux.Kernel.IO.Uring.Delivery = .single,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: ISO.`9945`.Kernel.Socket.Message.Options
        ) {
            self = .init()
            self.opcode = .socket.receive
            target.apply(to: &self)
            self.len = length
            self.setMessageFlags(flags)
            self.setBufferGroup(bufferGroup)
            self.flags.insert(.bufferSelect)
            if delivery == .multishot { self.setTransferOptions(.multishot) }
            self.data = data
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry {

        @inlinable @unsafe
        public mutating func read(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            vectors: UnsafeBufferPointer<ISO.`9945`.Kernel.IO.Vector.Segment>,
            offset: Linux.Kernel.IO.Uring.Offset,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .read.vectored.standard
            target.apply(to: &self)
            unsafe self.setAddr(vectors.baseAddress)
            self.setRawLength(UInt32(clamping: vectors.count))
            self.offset = offset
            self.data = data
        }

        @inlinable @unsafe
        public mutating func write(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            vectors: UnsafeBufferPointer<ISO.`9945`.Kernel.IO.Vector.Segment>,
            offset: Linux.Kernel.IO.Uring.Offset,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .write.vectored.standard
            target.apply(to: &self)
            unsafe self.setAddr(vectors.baseAddress)
            self.setRawLength(UInt32(clamping: vectors.count))
            self.offset = offset
            self.data = data
        }

        @inlinable @unsafe
        public mutating func read(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            buffer: UnsafeMutableRawPointer,
            length: Linux.Kernel.IO.Uring.Length,
            offset: Linux.Kernel.IO.Uring.Offset,
            bufferIndex: Linux.Kernel.IO.Uring.Buffer.Index,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .read.fixed
            target.apply(to: &self)
            unsafe self.setAddr(buffer)
            self.len = length
            self.offset = offset
            self.setBufferIndex(bufferIndex)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func write(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            buffer: UnsafeRawPointer,
            length: Linux.Kernel.IO.Uring.Length,
            offset: Linux.Kernel.IO.Uring.Offset,
            bufferIndex: Linux.Kernel.IO.Uring.Buffer.Index,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .write.fixed
            target.apply(to: &self)
            unsafe self.setAddr(buffer)
            self.len = length
            self.offset = offset
            self.setBufferIndex(bufferIndex)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func read(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            vectors: UnsafeBufferPointer<ISO.`9945`.Kernel.IO.Vector.Segment>,
            offset: Linux.Kernel.IO.Uring.Offset,
            bufferIndex: Linux.Kernel.IO.Uring.Buffer.Index,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .read.vectored.fixed
            target.apply(to: &self)
            unsafe self.setAddr(vectors.baseAddress)
            self.setRawLength(UInt32(clamping: vectors.count))
            self.offset = offset
            self.setBufferIndex(bufferIndex)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func write(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            vectors: UnsafeBufferPointer<ISO.`9945`.Kernel.IO.Vector.Segment>,
            offset: Linux.Kernel.IO.Uring.Offset,
            bufferIndex: Linux.Kernel.IO.Uring.Buffer.Index,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .write.vectored.fixed
            target.apply(to: &self)
            unsafe self.setAddr(vectors.baseAddress)
            self.setRawLength(UInt32(clamping: vectors.count))
            self.offset = offset
            self.setBufferIndex(bufferIndex)
            self.data = data
        }

        @inlinable
        public mutating func read(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            length: Linux.Kernel.IO.Uring.Length,
            offset: Linux.Kernel.IO.Uring.Offset,
            bufferGroup: Linux.Kernel.IO.Uring.Buffer.Group,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .read.multishot
            target.apply(to: &self)
            self.len = length
            self.offset = offset
            self.setBufferGroup(bufferGroup)
            self.flags.insert(.bufferSelect)
            self.data = data
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry {

        @inlinable
        public mutating func splice(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            source: borrowing ISO.`9945`.Kernel.Descriptor,
            offsets: (
                input: Linux.Kernel.IO.Uring.Offset, output: Linux.Kernel.IO.Uring.Offset
            ),
            length: Linux.Kernel.IO.Uring.Length,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: Linux.Kernel.Pipe.Splice.Options
        ) {
            self = .init()
            self.opcode = .pipe.splice
            target.apply(to: &self)
            self.setSpliceSource(source)
            self.addr = offsets.input.underlying
            self.offset = offsets.output
            self.len = length
            self.setSpliceFlags(flags)
            self.data = data
        }

        @inlinable
        public mutating func tee(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            source: borrowing ISO.`9945`.Kernel.Descriptor,
            length: Linux.Kernel.IO.Uring.Length,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: Linux.Kernel.Pipe.Splice.Options
        ) {
            self = .init()
            self.opcode = .pipe.tee
            target.apply(to: &self)
            self.setSpliceSource(source)
            self.len = length
            self.setSpliceFlags(flags)
            self.data = data
        }

        @inlinable
        public mutating func ftruncate(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            length: Linux.Kernel.IO.Uring.Offset,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .file.ftruncate
            target.apply(to: &self)

            self.offset = length
            self.data = data
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry {

        @inlinable @unsafe
        public mutating func openat(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            path: UnsafePointer<CChar>,
            access: ISO.`9945`.Kernel.File.Open.Access = .readOnly,
            mode: ISO.`9945`.Kernel.File.Permissions = .none,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            options: ISO.`9945`.Kernel.File.Open.Options = []
        ) {
            self = .init()
            self.opcode = .file.openat
            target.apply(to: &self)
            unsafe self.setAddr(path)

            self.opFlags = Int32(access) | Int32(options)
            self.setFilePermissions(mode)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func openat(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            path: UnsafePointer<CChar>,
            slot: UInt32,
            access: ISO.`9945`.Kernel.File.Open.Access = .readOnly,
            mode: ISO.`9945`.Kernel.File.Permissions = .none,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            options: ISO.`9945`.Kernel.File.Open.Options = []
        ) {
            unsafe self.openat(target: target, path: path, access: access, mode: mode, data: data, options: options)
            self.setFileSlot(slot)
        }

        @inlinable @unsafe
        public mutating func openat2(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            path: UnsafePointer<CChar>,
            how: UnsafePointer<Linux.Kernel.File.Open.How>,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .file.openat2
            target.apply(to: &self)
            unsafe self.setAddr(path)
            self.setRawLength(UInt32(clamping: MemoryLayout<Linux.Kernel.File.Open.How>.size))
            unsafe self.setOffset(how)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func statx(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            path: UnsafePointer<CChar>,
            mask: Linux.Kernel.File.Statx.Mask,
            buffer: UnsafeMutablePointer<Linux.Kernel.File.Statx>,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: ISO.`9945`.Kernel.File.At.Options
        ) {
            self = .init()
            self.opcode = .file.statx
            target.apply(to: &self)
            unsafe self.setAddr(path)
            self.setAtFlags(flags)
            self.setRawLength(.init(mask))
            unsafe self.setOffset(buffer)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func renameat(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            oldPath: UnsafePointer<CChar>,
            newDirFd: Int32,
            newPath: UnsafePointer<CChar>,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: Linux.Kernel.File.Rename.Options
        ) {
            self = .init()
            self.opcode = .file.renameat
            target.apply(to: &self)
            unsafe self.setAddr(oldPath)
            self.setRawLength(UInt32(bitPattern: newDirFd))
            unsafe self.setOffset(newPath)
            self.setRenameFlags(flags)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func unlinkat(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            path: UnsafePointer<CChar>,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: ISO.`9945`.Kernel.File.At.Options
        ) {
            self = .init()
            self.opcode = .file.unlinkat
            target.apply(to: &self)
            unsafe self.setAddr(path)
            self.setAtFlags(flags)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func mkdirat(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            path: UnsafePointer<CChar>,
            mode: UInt32,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .file.mkdirat
            target.apply(to: &self)
            unsafe self.setAddr(path)
            self.setRawLength(mode)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func symlinkat(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            linkTarget: UnsafePointer<CChar>,
            linkPath: UnsafePointer<CChar>,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .file.symlinkat
            target.apply(to: &self)
            unsafe self.setAddr(linkTarget)
            unsafe self.setOffset(linkPath)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func linkat(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            oldPath: UnsafePointer<CChar>,
            newDirFd: Int32,
            newPath: UnsafePointer<CChar>,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: ISO.`9945`.Kernel.File.At.Options
        ) {
            self = .init()
            self.opcode = .file.linkat
            target.apply(to: &self)
            unsafe self.setAddr(oldPath)
            self.setRawLength(UInt32(bitPattern: newDirFd))
            unsafe self.setOffset(newPath)
            self.setAtFlags(flags)
            self.data = data
        }

        @inlinable
        public mutating func fallocate(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            mode: Linux.Kernel.IO.Uring.File.Allocate,
            offset: Linux.Kernel.IO.Uring.Offset,
            length: UInt64,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .file.fallocate
            target.apply(to: &self)

            self.addr = length
            self.setRawLength(UInt32(bitPattern: mode.rawBits))
            self.offset = offset
            self.data = data
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry {

        @inlinable
        public mutating func socket(
            domain: ISO.`9945`.Kernel.Socket.Address.Family,
            kind: ISO.`9945`.Kernel.Socket.Kind,
            protocol: Linux.Kernel.Socket.`Protocol` = .auto,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: ISO.`9945`.Kernel.Socket.Options
        ) {
            self = .init()
            self.opcode = .socket.create
            self.setSocketDomain(domain)
            self.setSocketFlags(flags)
            self.setSocketProtocol(`protocol`)
            self.setSocketKind(kind)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func bind(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            address: UnsafePointer<ISO.`9945`.Kernel.Socket.Address.Storage>,
            length: UInt32,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .socket.bind
            target.apply(to: &self)
            unsafe self.setAddr(address)
            self.setAddressLength(length)
            self.data = data
        }

        @inlinable
        public mutating func listen(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            backlog: Int32,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .socket.listen
            target.apply(to: &self)
            self.setListenBacklog(backlog)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func send(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            message: UnsafePointer<ISO.`9945`.Kernel.Socket.Message.Header>,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: ISO.`9945`.Kernel.Socket.Message.Options
        ) {
            self = .init()
            self.opcode = .socket.message.send
            target.apply(to: &self)
            unsafe self.setAddr(message)
            self.setRawLength(1)
            self.setMessageFlags(flags)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func recv(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            message: UnsafeMutablePointer<ISO.`9945`.Kernel.Socket.Message.Header>,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: ISO.`9945`.Kernel.Socket.Message.Options
        ) {
            self = .init()
            self.opcode = .socket.message.receive
            target.apply(to: &self)
            unsafe self.setAddr(message)
            self.setRawLength(1)
            self.setMessageFlags(flags)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func send(
            transfer: Linux.Kernel.IO.Uring.Socket.Transfer.Options,
            target: borrowing Linux.Kernel.IO.Uring.Target,
            buffer: UnsafeRawPointer,
            length: Linux.Kernel.IO.Uring.Length,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: ISO.`9945`.Kernel.Socket.Message.Options
        ) {
            self = .init()
            self.opcode = .send.zero.copy
            target.apply(to: &self)
            unsafe self.setAddr(buffer)
            self.len = length
            self.setMessageFlags(flags)
            self.setTransferOptions(transfer)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func send(
            transfer: Linux.Kernel.IO.Uring.Socket.Transfer.Options,
            target: borrowing Linux.Kernel.IO.Uring.Target,
            message: UnsafePointer<ISO.`9945`.Kernel.Socket.Message.Header>,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: ISO.`9945`.Kernel.Socket.Message.Options
        ) {
            self = .init()
            self.opcode = .send.zero.msg
            target.apply(to: &self)
            unsafe self.setAddr(message)
            self.setRawLength(1)
            self.setMessageFlags(flags)
            self.setTransferOptions(transfer)
            self.data = data
        }

        @inlinable
        public mutating func shutdown(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            how: Linux.Kernel.Socket.Shutdown.Mode,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .socket.shutdown
            target.apply(to: &self)
            self.setShutdownMode(how)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func epoll(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            operation: Linux.Kernel.Event.Poll.Operation,
            event: UnsafeMutablePointer<Linux.Kernel.Event.Poll.Event>?,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .epoll.ctl
            target.apply(to: &self)
            unsafe self.setAddr(event)
            self.setEpollOperation(operation)
            self.setEpollDescriptor(descriptor)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func epoll(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            events: UnsafeMutablePointer<Linux.Kernel.Event.Poll.Event>,
            maxEvents: Int32,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .epoll.wait
            target.apply(to: &self)
            unsafe self.setAddr(events)
            self.setEpollMaxEvents(maxEvents)
            self.data = data
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry {

        @inlinable @unsafe
        public mutating func timeout(
            after timespec: UnsafePointer<Linux.Kernel.Time.Specification>,
            count: UInt32 = 0,
            clock: Linux.Kernel.IO.Uring.Clock = .monotonic,
            delivery: Linux.Kernel.IO.Uring.Delivery = .single,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .timeout.standard
            Linux.Kernel.IO.Uring.Target.none.apply(to: &self)
            unsafe self.setAddr(timespec)
            self.setRawLength(1)
            self.setRawOffset(UInt64(count))
            self.configureTimeout(clock: clock, options: delivery == .multishot ? .multishot : [])
            self.data = data
        }

        @inlinable @unsafe
        public mutating func timeout(
            deadline timespec: UnsafePointer<Linux.Kernel.Time.Specification>,
            count: UInt32 = 0,
            clock: Linux.Kernel.IO.Uring.Clock = .monotonic,
            delivery: Linux.Kernel.IO.Uring.Delivery = .single,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .timeout.standard
            Linux.Kernel.IO.Uring.Target.none.apply(to: &self)
            unsafe self.setAddr(timespec)
            self.setRawLength(1)
            self.setRawOffset(UInt64(count))
            let options: Linux.Kernel.IO.Uring.Timeout.Options =
                delivery == .multishot ? [.absolute, .multishot] : .absolute
            self.configureTimeout(clock: clock, options: options)
            self.data = data
        }

        @inlinable
        public mutating func timeout(
            remove target: Linux.Kernel.IO.Uring.Operation.Data,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .timeout.remove
            Linux.Kernel.IO.Uring.Target.none.apply(to: &self)
            self.setAddr(target)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func timeout(
            update target: Linux.Kernel.IO.Uring.Operation.Data,
            after timespec: UnsafePointer<Linux.Kernel.Time.Specification>,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .timeout.remove
            Linux.Kernel.IO.Uring.Target.none.apply(to: &self)
            self.setAddr(target)
            unsafe self.setOffset(timespec)
            self.configureTimeout(clock: .monotonic, options: .update)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func timeout(
            update target: Linux.Kernel.IO.Uring.Operation.Data,
            deadline timespec: UnsafePointer<Linux.Kernel.Time.Specification>,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .timeout.remove
            Linux.Kernel.IO.Uring.Target.none.apply(to: &self)
            self.setAddr(target)
            unsafe self.setOffset(timespec)
            self.configureTimeout(clock: .monotonic, options: [.update, .absolute])
            self.data = data
        }

        @inlinable @unsafe
        public mutating func timeout(
            link timespec: UnsafePointer<Linux.Kernel.Time.Specification>,
            clock: Linux.Kernel.IO.Uring.Clock = .monotonic,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .timeout.link
            Linux.Kernel.IO.Uring.Target.none.apply(to: &self)
            unsafe self.setAddr(timespec)
            self.setRawLength(1)
            self.configureTimeout(clock: clock)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func timeout(
            linkDeadline timespec: UnsafePointer<Linux.Kernel.Time.Specification>,
            clock: Linux.Kernel.IO.Uring.Clock = .monotonic,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .timeout.link
            Linux.Kernel.IO.Uring.Target.none.apply(to: &self)
            unsafe self.setAddr(timespec)
            self.setRawLength(1)
            self.configureTimeout(clock: clock, options: .absolute)
            self.data = data
        }

        @inlinable
        public mutating func poll(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            events: Linux.Kernel.Event.Poll.Events,
            delivery: Linux.Kernel.IO.Uring.Delivery = .single,
            trigger: Linux.Kernel.IO.Uring.Poll.Trigger = .edge,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .poll.add
            target.apply(to: &self)
            self.setPollEvents(events)
            var options = trigger.option
            if delivery == .multishot { options.insert(.multishot) }
            self.setPollOptions(options)
            self.data = data
        }

        @inlinable
        public mutating func poll(
            remove target: Linux.Kernel.IO.Uring.Operation.Data,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .poll.remove
            Linux.Kernel.IO.Uring.Target.none.apply(to: &self)
            self.setAddr(target)
            self.data = data
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry {

        @inlinable
        public mutating func message(
            ring fd: Int32,
            value: UInt32,
            targetData: Linux.Kernel.IO.Uring.Operation.Data,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: Linux.Kernel.IO.Uring.Message.Options
        ) {
            self = .init()
            self.opcode = .ring.msg
            self.setMessageRingFd(fd)
            self.setMessageValue(value)
            self.setMessageTarget(targetData)
            self.setMessageRingFlags(flags)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func provide(
            buffer: UnsafeRawPointer,
            length: Linux.Kernel.IO.Uring.Length,
            count: Int32,
            group: Linux.Kernel.IO.Uring.Buffer.Group,
            startId: UInt16,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .buffer.provide
            self.setBufferCount(count)
            unsafe self.setAddr(buffer)
            self.len = length
            self.setBufferStartID(startId)
            self.setBufferGroup(group)
            self.data = data
        }

        @inlinable
        public mutating func remove(
            bufferCount count: Int32,
            group: Linux.Kernel.IO.Uring.Buffer.Group,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .buffer.remove
            self.setBufferCount(count)
            self.setBufferGroup(group)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func files(
            update fds: UnsafePointer<Int32>,
            count: UInt32,
            offset: UInt32,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .file.update
            Linux.Kernel.IO.Uring.Target.none.apply(to: &self)
            unsafe self.setAddr(fds)
            self.setRawLength(count)
            self.setRawOffset(UInt64(offset))
            self.data = data
        }

        @inlinable
        public mutating func command(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            op: UInt32,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .ring.cmd
            target.apply(to: &self)
            self.commandOpcode = op
            self.data = data
        }

        @inlinable
        public mutating func install(
            fd: UInt32,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: Linux.Kernel.IO.Uring.Fixed.Install.Options
        ) {
            self = .init()
            self.opcode = .fixed.install
            self.setFd(Int32(bitPattern: fd))
            self.setInstallFlags(flags)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func pipe(
            fds: UnsafeMutablePointer<Int32>,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: Linux.Kernel.Pipe.Options
        ) {
            self = .init()
            self.opcode = .pipe.create
            Linux.Kernel.IO.Uring.Target.none.apply(to: &self)
            unsafe self.setAddr(fds)
            self.setPipeCreateFlags(flags)
            self.data = data
        }

        @inlinable
        public mutating func nop128(data: Linux.Kernel.IO.Uring.Operation.Data) {
            self = .init()
            self.opcode = .nop128
            self.data = data
        }

        @inlinable @unsafe
        public mutating func waitid(
            options: ISO.`9945`.Kernel.Process.Wait.Options,
            kind: ISO.`9945`.Kernel.Process.Wait.Kind,
            id: ISO.`9945`.Kernel.Process.ID,
            info: UnsafeMutablePointer<ISO.`9945`.Kernel.Signal.Information>,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: Linux.Kernel.IO.Uring.Wait.Options
        ) {
            self = .init()
            self.opcode = .wait.id
            self.setWaitidProcess(id)
            self.setWaitidKind(kind)
            unsafe self.setOffset(info)
            self.setWaitidOptions(options)
            self.setWaitidFlags(flags)
            self.data = data
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry {

        @inlinable
        public mutating func fadvise(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            offset: Linux.Kernel.IO.Uring.Offset,
            length: Linux.Kernel.IO.Uring.Length,
            advice: ISO.`9945`.Kernel.File.Advice,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .file.fadvise
            target.apply(to: &self)
            self.offset = offset
            self.len = length
            self.setFileAdvice(advice)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func madvise(
            addr: UnsafeMutableRawPointer,
            length: Linux.Kernel.IO.Uring.Length,
            advice: Memory.Map.Advice,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .memory.madvise
            Linux.Kernel.IO.Uring.Target.none.apply(to: &self)
            unsafe self.setAddr(addr)
            self.len = length
            self.setMemoryAdvice(advice)
            self.data = data
        }

        @inlinable
        public mutating func sync(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            offset: Linux.Kernel.IO.Uring.Offset,
            length: Linux.Kernel.IO.Uring.Length,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: Linux.Kernel.File.Sync.Range.Options
        ) {
            self = .init()
            self.opcode = .sync.file.range
            target.apply(to: &self)
            self.offset = offset
            self.len = length
            self.setSyncRangeFlags(flags)
            self.data = data
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry {

        @inlinable @unsafe
        public mutating func futex(
            wait futex: UnsafePointer<UInt32>,
            value: UInt64,
            mask: UInt64,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: Linux.Kernel.Futex.Options
        ) {
            self = .init()
            self.opcode = .futex.wait

            unsafe self.setAddr(futex)
            self.offset = Linux.Kernel.IO.Uring.Offset(value)
            self.setFutexFlags(flags)
            self.setAddr3(mask)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func futex(
            wake futex: UnsafePointer<UInt32>,
            value: UInt64,
            mask: UInt64,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: Linux.Kernel.Futex.Options
        ) {
            self = .init()
            self.opcode = .futex.wake

            unsafe self.setAddr(futex)
            self.offset = Linux.Kernel.IO.Uring.Offset(value)
            self.setFutexFlags(flags)
            self.setAddr3(mask)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func futex(
            wait entries: UnsafePointer<Linux.Kernel.Futex.Wait.Entry>,
            count: UInt32,
            data: Linux.Kernel.IO.Uring.Operation.Data,
            flags: Linux.Kernel.Futex.Options
        ) {
            self = .init()
            self.opcode = .futex.waitv

            unsafe self.setAddr(entries)
            self.setRawLength(count)
            self.setFutexFlags(flags)
            self.data = data
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Entry {

        @inlinable @unsafe
        public mutating func fsetxattr(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            name: UnsafePointer<CChar>,
            value: UnsafeRawPointer,
            length: Linux.Kernel.IO.Uring.Length,
            disposition: Linux.Kernel.IO.Uring.File.Xattr.Disposition = .createOrReplace,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .xattr.fset
            target.apply(to: &self)
            unsafe self.setAddr(name)
            self.len = length
            unsafe self.setOffset(value)
            self.setXattrDisposition(disposition)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func setxattr(
            name: UnsafePointer<CChar>,
            value: UnsafeRawPointer,
            path: UnsafePointer<CChar>,
            length: Linux.Kernel.IO.Uring.Length,
            disposition: Linux.Kernel.IO.Uring.File.Xattr.Disposition = .createOrReplace,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .xattr.set

            unsafe self.setAddr(name)
            self.len = length
            unsafe self.setOffset(value)
            unsafe self.setAddr3(path)
            self.setXattrDisposition(disposition)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func fgetxattr(
            target: borrowing Linux.Kernel.IO.Uring.Target,
            name: UnsafePointer<CChar>,
            value: UnsafeMutableRawPointer,
            length: Linux.Kernel.IO.Uring.Length,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .xattr.fget
            target.apply(to: &self)
            unsafe self.setAddr(name)
            self.len = length
            unsafe self.setOffset(value)
            self.data = data
        }

        @inlinable @unsafe
        public mutating func getxattr(
            name: UnsafePointer<CChar>,
            value: UnsafeMutableRawPointer,
            path: UnsafePointer<CChar>,
            length: Linux.Kernel.IO.Uring.Length,
            data: Linux.Kernel.IO.Uring.Operation.Data
        ) {
            self = .init()
            self.opcode = .xattr.get

            unsafe self.setAddr(name)
            self.len = length
            unsafe self.setOffset(value)
            unsafe self.setAddr3(path)
            self.data = data
        }
    }

#endif
