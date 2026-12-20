public import Path

extension Linux.Control.Group {

    package struct Membership: Sendable, Hashable {
        package var hierarchy: Int

        package var controllers: [Swift::String]

        package var path: Path

        package init(hierarchy: Int, controllers: [Swift::String], path: Path) {
            self.hierarchy = hierarchy
            self.controllers = controllers
            self.path = path
        }
    }
}

extension Linux.Control.Group.Membership {

    package var isUnified: Bool { hierarchy == 0 && controllers.isEmpty }

    package init?(_ line: some StringProtocol) {
        let fields = line.split(separator: ":", maxSplits: 2, omittingEmptySubsequences: false)
        guard fields.count == 3, let hierarchy = Int(fields[0]), fields[2].hasPrefix("/") else { return nil }
        let path: Path
        do throws(Path.Error) {
            path = try Path(validating: Swift::String(fields[2]))
        } catch {
            return nil
        }
        self.init(
            hierarchy: hierarchy,
            controllers: fields[1].split(separator: ",").map { Swift::String($0) },
            path: path
        )
    }

    package static func all(parsing text: some StringProtocol) throws(Linux.Process.Error) -> [Self] {
        var memberships: [Self] = []
        for (offset, line) in text.split(separator: "\n", omittingEmptySubsequences: false).enumerated() {
            if line.isEmpty { continue }
            guard let membership = Self(line) else { throw .malformed(line: offset + 1) }
            memberships.append(membership)
        }
        return memberships
    }
}
