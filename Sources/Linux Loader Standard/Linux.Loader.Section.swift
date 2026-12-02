#if Loader
    #if os(Linux) || os(FreeBSD) || os(OpenBSD) || os(Android)

        public import Linux_Standard_Core
        public import Loader_Vocabulary

        extension Linux_Standard_Core::Linux.Loader {

            public enum Section: Sendable {}
        }

        extension Linux_Standard_Core::Linux.Loader.Section {

            public typealias Name = Loader.Section.Name

            public typealias Bounds = Loader.Section.Bounds
        }

        extension Linux_Standard_Core::Linux.Loader.Section {

            public static func all(_ name: Name) -> [Bounds] {
                guard let sectionName = name.elf else {

                    return []
                }

                return enumerateSections(named: sectionName)
            }

            private static func enumerateSections(named sectionName: StaticString) -> [Bounds] {
                guard let slot = Slot.all.first(where: { $0.is(sectionName) }) else {

                    return []
                }
                var search = Search(slot: slot, bounds: [])
                withUnsafeMutablePointer(to: &search) { search in
                    unsafe swift_enumerateAllMetadataSections(
                        { sections, context in
                            let search = unsafe context!.assumingMemoryBound(to: Search.self)
                            unsafe search.pointee.collect(from: sections)
                            return true
                        },
                        search
                    )
                }
                return search.bounds
            }
        }

        extension Linux_Standard_Core::Linux.Loader.Section {

            /// A range of `swift::MetadataSections`, the record the Swift runtime keeps for each loaded ELF image:
            /// four words (version, base address, two unused), then one (start, length) pair of words per section.
            fileprivate struct Slot {
                let name: StaticString
                let index: Int
                let version: UInt

                func `is`(_ other: StaticString) -> Bool {
                    name.withUTF8Buffer { name in
                        other.withUTF8Buffer { other in unsafe name.elementsEqual(other) }
                    }
                }

                static let all: [Slot] = [
                    Slot(name: "swift5_protocols", index: 0, version: 1),
                    Slot(name: "swift5_protocol_conformances", index: 1, version: 1),
                    Slot(name: "swift5_type_metadata", index: 2, version: 1),
                    Slot(name: "swift5_typeref", index: 3, version: 1),
                    Slot(name: "swift5_reflstr", index: 4, version: 1),
                    Slot(name: "swift5_fieldmd", index: 5, version: 1),
                    Slot(name: "swift5_assocty", index: 6, version: 1),
                    Slot(name: "swift5_replace", index: 7, version: 1),
                    Slot(name: "swift5_replac2", index: 8, version: 1),
                    Slot(name: "swift5_builtin", index: 9, version: 1),
                    Slot(name: "swift5_capture", index: 10, version: 1),
                    Slot(name: "swift5_accessible_functions", index: 12, version: 1),
                    Slot(name: "swift5_runtime_attributes", index: 13, version: 3),
                    Slot(name: "swift5_tests", index: 14, version: 4),
                ]
            }

            fileprivate struct Search {
                let slot: Slot
                var bounds: [Bounds]

                mutating func collect(from sections: UnsafeRawPointer) {
                    let word = MemoryLayout<UInt>.stride
                    guard unsafe sections.load(as: UInt.self) >= slot.version else { return }
                    let base = unsafe sections.load(fromByteOffset: word, as: UnsafeRawPointer?.self)
                    let offset = (4 + 2 * slot.index) * word
                    let start = unsafe sections.load(fromByteOffset: offset, as: UnsafeRawPointer?.self)
                    let length = unsafe sections.load(fromByteOffset: offset + word, as: Int.self)
                    guard let start = unsafe start, length > 0 else { return }
                    unsafe bounds.append(Bounds(imageAddress: base, buffer: UnsafeRawBufferPointer(start: start, count: length)))
                }
            }
        }

        /// The Swift runtime's enumeration of every image it registered (`ImageInspectionCommon.h`), on ELF platforms.
        @_silgen_name("swift_enumerateAllMetadataSections")
        private func swift_enumerateAllMetadataSections(
            _ body: @convention(c) (_ sections: UnsafeRawPointer, _ context: UnsafeMutableRawPointer?) -> Bool,
            _ context: UnsafeMutableRawPointer?
        )

    #endif
#endif
