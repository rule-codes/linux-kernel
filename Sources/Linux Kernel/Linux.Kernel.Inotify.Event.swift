#if os(Linux)

    extension Linux.Kernel.Inotify {

        @frozen public struct Event: Hashable, Sendable {

            public let watch: Watch?

            public let mask: Mask

            public let cookie: Cookie

            public let name: [UInt8]

            public init(watch: Watch?, mask: Mask, cookie: Cookie, name: [UInt8]) {
                self.watch = watch
                self.mask = mask
                self.cookie = cookie
                self.name = name
            }
        }
    }

    extension Linux.Kernel.Inotify.Event {

        private static var header: Int { 16 }

        public static func decode(_ bytes: Span<UInt8>) throws(Linux.Kernel.Inotify.Error) -> [Self] {
            var events: [Self] = []
            var offset = 0
            while offset < bytes.count {
                guard bytes.count - offset >= header else { throw .truncated }
                let descriptor = Int32(bitPattern: word(bytes, at: offset))
                let mask = word(bytes, at: offset + 4)
                let cookie = word(bytes, at: offset + 8)
                let length = Int(word(bytes, at: offset + 12))
                offset += header
                guard bytes.count - offset >= length else { throw .truncated }
                var name: [UInt8] = []
                name.reserveCapacity(length)
                for index in offset..<(offset + length) {
                    let byte = bytes[index]
                    if byte == 0 { break }
                    name.append(byte)
                }
                offset += length
                events.append(
                    Self(
                        watch: descriptor < 0 ? nil : Linux.Kernel.Inotify.Watch(rawValue: descriptor),
                        mask: Linux.Kernel.Inotify.Mask(rawValue: mask),
                        cookie: Linux.Kernel.Inotify.Cookie(rawValue: cookie),
                        name: name
                    )
                )
            }
            return events
        }

        private static func word(_ bytes: Span<UInt8>, at offset: Int) -> UInt32 {
            var value: UInt32 = 0
            for index in 0..<4 {
                #if _endian(little)
                    value |= UInt32(bytes[offset + index]) << (8 * index)
                #else
                    value |= UInt32(bytes[offset + index]) << (8 * (3 - index))
                #endif
            }
            return value
        }
    }

#endif
