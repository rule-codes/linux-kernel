#if Loader
    #if os(Linux) || os(FreeBSD) || os(OpenBSD) || os(Android)

        public import Linux_Kernel
        public import Loader_Vocabulary

        extension Linux_Kernel::Linux.Loader {

            public enum Section: Sendable {}
        }

        extension Linux_Kernel::Linux.Loader.Section {

            public static func all(_ name: Loader.Section.Name) -> [Loader.Section.Bounds] {
                guard let sectionName = name.elf else {

                    return []
                }

                return enumerateSections(named: sectionName)
            }

            private static func enumerateSections(named sectionName: StaticString) -> [Loader.Section.Bounds] {
                guard let slot = Slot.all.first(where: { $0.is(sectionName) }) else {

                    return []
                }
                var search = Search(slot: slot, bounds: [])
                withUnsafeMutablePointer(to: &search) { search in
                    unsafe swift_enumerateAllMetadataSections(
                        { sections, context in
                            guard let context = unsafe context else { return false }
                            let search = unsafe context.assumingMemoryBound(to: Search.self)
                            unsafe search.pointee.collect(from: sections)
                            return true
                        },
                        search
                    )
                }
                return search.bounds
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
