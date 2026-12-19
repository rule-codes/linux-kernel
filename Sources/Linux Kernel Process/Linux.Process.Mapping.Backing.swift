public import Path

extension Linux.Process.Mapping {

    public enum Backing: Sendable, Hashable {
        case file(Path)
        case deleted(Path)
        case region(Region)
    }
}

extension Linux.Process.Mapping.Backing {

    private static let deletedSuffix = " (deleted)"

    public init?(_ text: String) {
        if text.hasPrefix("[") && text.hasSuffix("]") {
            self = .region(Region(text))
            return
        }
        let deleted = text.hasSuffix(Self.deletedSuffix)
        let name = deleted ? String(text.dropLast(Self.deletedSuffix.count)) : text
        do throws(Path.Error) {
            let path = try Path(validating: name)
            self = deleted ? .deleted(path) : .file(path)
        } catch {
            return nil
        }
    }
}
