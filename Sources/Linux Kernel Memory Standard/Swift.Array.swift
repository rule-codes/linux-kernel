extension Swift.Array {

    internal func last(startingBy value: UInt64, _ start: (Element) -> UInt64) -> Element? {
        var found: Element?
        var rest = self[...]
        while let middle = rest.dropFirst(rest.count / 2).first {
            if start(middle) <= value {
                found = middle
                rest = rest.dropFirst(rest.count / 2).dropFirst()
            } else {
                rest = rest.prefix(rest.count / 2)
            }
        }
        return found
    }
}
