#if Loader
    #if os(Linux) || os(FreeBSD) || os(OpenBSD) || os(Android)

        internal import Linux
        internal import Loader

        extension Linux::Linux.Loader.Section {

            internal struct Search {
                let slot: Slot
                var bounds: [Loader.Section.Bounds]
            }
        }

        extension Linux::Linux.Loader.Section.Search {

            mutating func collect(from sections: UnsafeRawPointer) {
                let words = unsafe sections.assumingMemoryBound(to: UInt.self)
                guard unsafe words[0] >= slot.version else { return }
                let base = unsafe UnsafeRawPointer(bitPattern: words[1])
                let section = 4 &+ 2 &* slot.index
                let start = unsafe UnsafeRawPointer(bitPattern: words[section])
                let length = unsafe Int(bitPattern: words[section &+ 1])
                guard let start = unsafe start, length > 0 else { return }
                unsafe bounds.append(
                    Loader.Section.Bounds(imageAddress: base, buffer: UnsafeRawBufferPointer(start: start, count: length))
                )
            }
        }

    #endif
#endif
