#if Loader
    #if os(Linux) || os(FreeBSD) || os(OpenBSD) || os(Android)

        internal import Linux_Kernel
        internal import Loader_Vocabulary

        extension Linux_Kernel::Linux.Loader.Section {

            /// The sections found so far for one slot, while the runtime enumerates its images.
            internal struct Search {
                let slot: Slot
                var bounds: [Loader.Section.Bounds]
            }
        }

        extension Linux_Kernel::Linux.Loader.Section.Search {

            mutating func collect(from sections: UnsafeRawPointer) {
                let word = MemoryLayout<UInt>.stride
                guard unsafe sections.load(as: UInt.self) >= slot.version else { return }
                let base = unsafe sections.load(fromByteOffset: word, as: UnsafeRawPointer?.self)
                let offset = (4 + 2 * slot.index) * word
                let start = unsafe sections.load(fromByteOffset: offset, as: UnsafeRawPointer?.self)
                let length = unsafe sections.load(fromByteOffset: offset + word, as: Int.self)
                guard let start = unsafe start, length > 0 else { return }
                unsafe bounds.append(
                    Loader.Section.Bounds(imageAddress: base, buffer: UnsafeRawBufferPointer(start: start, count: length))
                )
            }
        }

    #endif
#endif
