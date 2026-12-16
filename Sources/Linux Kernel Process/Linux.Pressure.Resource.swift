extension Linux.Pressure {

    @frozen public enum Resource: Swift::String, Sendable, Hashable, CaseIterable {
        case memory

        case cpu

        case io
    }
}
