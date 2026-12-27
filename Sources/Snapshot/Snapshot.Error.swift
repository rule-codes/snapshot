extension Snapshot {

    @frozen public struct Error: Swift.Error, Hashable, CustomStringConvertible {
        public let description: String

        public init(_ description: String) {
            self.description = description
        }
    }
}
