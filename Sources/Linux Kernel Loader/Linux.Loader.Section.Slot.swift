#if Loader
    #if os(Linux) || os(FreeBSD) || os(OpenBSD) || os(Android)

        internal import Linux_Kernel

        extension Linux_Kernel::Linux.Loader.Section {

            /// A range of `swift::MetadataSections`, the record the Swift runtime keeps for each loaded ELF image:
            /// four words (version, base address, two unused), then one (start, length) pair of words per section.
            internal struct Slot {
                let name: StaticString
                let index: Int
                let version: UInt
            }
        }

        extension Linux_Kernel::Linux.Loader.Section.Slot {

            static let all: [Self] = [
                Self(name: "swift5_protocols", index: 0, version: 1),
                Self(name: "swift5_protocol_conformances", index: 1, version: 1),
                Self(name: "swift5_type_metadata", index: 2, version: 1),
                Self(name: "swift5_typeref", index: 3, version: 1),
                Self(name: "swift5_reflstr", index: 4, version: 1),
                Self(name: "swift5_fieldmd", index: 5, version: 1),
                Self(name: "swift5_assocty", index: 6, version: 1),
                Self(name: "swift5_replace", index: 7, version: 1),
                Self(name: "swift5_replac2", index: 8, version: 1),
                Self(name: "swift5_builtin", index: 9, version: 1),
                Self(name: "swift5_capture", index: 10, version: 1),
                Self(name: "swift5_accessible_functions", index: 12, version: 1),
                Self(name: "swift5_runtime_attributes", index: 13, version: 3),
                Self(name: "swift5_tests", index: 14, version: 4),
            ]

            func `is`(_ other: StaticString) -> Bool {
                name.withUTF8Buffer { name in
                    other.withUTF8Buffer { other in unsafe name.elementsEqual(other) }
                }
            }
        }

    #endif
#endif
