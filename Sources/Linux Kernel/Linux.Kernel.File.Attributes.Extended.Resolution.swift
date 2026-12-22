#if os(Linux)

    extension Linux.Kernel.File.Attributes.Extended {

        @frozen public enum Resolution: Hashable {

            case follow

            case link
        }
    }

#endif
