#if os(Linux)

    extension Linux.Kernel.Inotify {

        @frozen public struct Event: Hashable {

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

        public static func decode(_ bytes: Span<UInt8>) throws(Linux.Kernel.Inotify.Error) -> [Self] {
            var events: [Self] = []
            var rest = bytes
            while !rest.isEmpty {
                guard rest.count >= 16 else { throw .truncated }
                let descriptor = Int32(bitPattern: word(rest, at: 0))
                let mask = word(rest, at: 4)
                let cookie = word(rest, at: 8)
                let length = Int(word(rest, at: 12))
                rest = rest.extracting(droppingFirst: 16)
                guard rest.count >= length else { throw .truncated }
                var name: [UInt8] = []
                name.reserveCapacity(length)
                for index in rest.indices {
                    let byte = rest[index]
                    guard index < length, byte != 0 else { break }
                    name.append(byte)
                }
                rest = rest.extracting(droppingFirst: length)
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
