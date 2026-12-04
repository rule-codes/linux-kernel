#if os(Linux)

    extension Linux.Kernel.File.Attributes.Extended {

        /// Which file a path names when it ends in a symbolic link: the file the link resolves to, or the link itself.
        public enum Resolution: Sendable, Hashable {

            case follow

            case link
        }
    }

#endif
