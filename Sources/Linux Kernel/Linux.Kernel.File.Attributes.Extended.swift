#if os(Linux)

    @_spi(Syscall) public import ISO_9945
    import ISO_9945_Kernel_File
    public import Path
    public import String
    import Error

    internal import ISO_9945_C_Library
    internal import Linux_Kernel_Shims

    extension Linux.Kernel.File.Attributes {

        public enum Extended {}
    }

    extension Linux.Kernel.File.Attributes.Extended {

        @unsafe
        private static func withCName<R, E: Swift::Error>(
            _ name: Swift::String,
            _ body: (UnsafePointer<CChar>) throws(E) -> R
        ) throws(E) -> R {
            let outcome: Result<R, E> = name.withCString { pointer in
                do throws(E) {
                    return .success(try unsafe body(pointer))
                } catch {
                    return .failure(error)
                }
            }
            switch outcome {
            case .success(let value): return value
            case .failure(let error): throw error
            }
        }

        @unsafe
        private static func withCPath<R, E: Swift::Error>(
            _ path: borrowing Path.Borrowed,
            _ body: (UnsafePointer<CChar>) throws(E) -> R
        ) throws(E) -> R {
            try unsafe path.withUnsafePointer { pointer throws(E) in
                try unsafe body(UnsafeRawPointer(pointer).assumingMemoryBound(to: CChar.self))
            }
        }

        @unsafe
        internal static func probed<Element: BitwiseCopyable>(
            _ read: (UnsafeMutablePointer<Element>?, Int) -> Int
        ) throws(Linux.Kernel.File.Attributes.Extended.Error) -> [Element] {
            let size = read(nil, 0)
            guard size >= 0 else { throw .current() }
            if size == 0 { return [] }

            var result = 0
            let buffer = unsafe [Element](unsafeUninitializedCapacity: size) { memory, count in
                result = unsafe read(memory.baseAddress, size)
                count = Swift::max(result, 0)
            }
            if result >= 0 { return buffer }
            guard errno == ERANGE else { throw .current() }
            return try unsafe probed(read)
        }

        private static func names(_ buffer: [CChar]) -> [Swift::String] {
            buffer.split(separator: 0).compactMap { name in
                Swift::String(validating: name.map { UInt8(bitPattern: $0) }, as: UTF8.self)
            }
        }
    }

    extension Linux.Kernel.File.Attributes.Extended {

        public static func list(
            path: borrowing Path.Borrowed,
            resolution: Resolution = .follow
        ) throws(Linux.Kernel.File.Attributes.Extended.Error) -> [Swift::String] {
            let buffer = try unsafe withCPath(path) { cPath throws(Linux.Kernel.File.Attributes.Extended.Error) in
                try unsafe probed { (buffer: UnsafeMutablePointer<CChar>?, size) in
                    resolution == .follow
                        ? unsafe listxattr(cPath, buffer, size)
                        : unsafe llistxattr(cPath, buffer, size)
                }
            }
            return names(buffer)
        }

        public static func get(
            name: Swift::String,
            path: borrowing Path.Borrowed,
            resolution: Resolution = .follow
        ) throws(Linux.Kernel.File.Attributes.Extended.Error) -> [UInt8] {
            try unsafe withCName(name) { cName throws(Linux.Kernel.File.Attributes.Extended.Error) in
                try unsafe withCPath(path) { cPath throws(Linux.Kernel.File.Attributes.Extended.Error) in
                    try unsafe probed { (buffer: UnsafeMutablePointer<UInt8>?, size) in
                        resolution == .follow
                            ? unsafe getxattr(cPath, cName, buffer, size)
                            : unsafe lgetxattr(cPath, cName, buffer, size)
                    }
                }
            }
        }

        @unsafe
        public static func set(
            name: Swift::String,
            value: UnsafeRawBufferPointer,
            path: borrowing Path.Borrowed,
            resolution: Resolution = .follow
        ) throws(Linux.Kernel.File.Attributes.Extended.Error) {
            try unsafe withCName(name) { cName throws(Linux.Kernel.File.Attributes.Extended.Error) in
                try unsafe withCPath(path) { cPath throws(Linux.Kernel.File.Attributes.Extended.Error) in
                    let result =
                        resolution == .follow
                        ? unsafe setxattr(cPath, cName, value.baseAddress, value.count, 0)
                        : unsafe lsetxattr(cPath, cName, value.baseAddress, value.count, 0)
                    guard result == 0 else { throw .current() }
                }
            }
        }

        public static func remove(
            name: Swift::String,
            path: borrowing Path.Borrowed,
            resolution: Resolution = .follow
        ) throws(Linux.Kernel.File.Attributes.Extended.Error) {
            try unsafe withCName(name) { cName throws(Linux.Kernel.File.Attributes.Extended.Error) in
                try unsafe withCPath(path) { cPath throws(Linux.Kernel.File.Attributes.Extended.Error) in
                    let result =
                        resolution == .follow
                        ? unsafe removexattr(cPath, cName)
                        : unsafe lremovexattr(cPath, cName)
                    guard result == 0 else { throw .current() }
                }
            }
        }
    }

    extension Linux.Kernel.File.Attributes.Extended {

        public static func list(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Linux.Kernel.File.Attributes.Extended.Error) -> [Swift::String] {
            let fd = descriptor._rawValue
            let buffer = try unsafe probed { (buffer: UnsafeMutablePointer<CChar>?, size) in
                unsafe flistxattr(fd, buffer, size)
            }
            return names(buffer)
        }

        public static func get(
            name: Swift::String,
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Linux.Kernel.File.Attributes.Extended.Error) -> [UInt8] {
            let fd = descriptor._rawValue
            return try unsafe withCName(name) { cName throws(Linux.Kernel.File.Attributes.Extended.Error) in
                try unsafe probed { (buffer: UnsafeMutablePointer<UInt8>?, size) in
                    unsafe fgetxattr(fd, cName, buffer, size)
                }
            }
        }

        @unsafe
        public static func set(
            name: Swift::String,
            value: UnsafeRawBufferPointer,
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Linux.Kernel.File.Attributes.Extended.Error) {
            let fd = descriptor._rawValue
            try unsafe withCName(name) { cName throws(Linux.Kernel.File.Attributes.Extended.Error) in
                guard unsafe fsetxattr(fd, cName, value.baseAddress, value.count, 0) == 0 else {
                    throw .current()
                }
            }
        }

        public static func remove(
            name: Swift::String,
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Linux.Kernel.File.Attributes.Extended.Error) {
            let fd = descriptor._rawValue
            try unsafe withCName(name) { cName throws(Linux.Kernel.File.Attributes.Extended.Error) in
                guard unsafe fremovexattr(fd, cName) == 0 else { throw .current() }
            }
        }
    }

#endif
