extension Linux.Control {

    @frozen public enum Group {}
}

extension Linux.Control.Group {

    package static func microseconds(_ field: some StringProtocol) -> Int64? {
        Int64(field.trimmingWhitespace)
    }
}

extension StringProtocol {

    package var trimmingWhitespace: SubSequence {
        var slice = dropFirst(0)
        while let first = slice.first, first.isWhitespace { slice = slice.dropFirst() }
        while let last = slice.last, last.isWhitespace { slice = slice.dropLast() }
        return slice
    }
}
