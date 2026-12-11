#if os(Linux)

    extension Linux.Kernel.File.Attributes.Extended {

        @frozen public enum Resolution: Sendable, Hashable {

            case follow

            case link
        }
    }

#endif
