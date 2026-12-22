extension Linux.Pressure {

    @frozen public enum Resource: Swift::String, Hashable, CaseIterable {
        case memory

        case cpu

        case io
    }
}
