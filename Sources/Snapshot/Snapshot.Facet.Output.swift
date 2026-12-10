extension Snapshot.Facet {

    @frozen public struct Output: Sendable {
        public let name: String
        public let value: Value

        public init(name: String, value: Value) {
            self.name = name
            self.value = value
        }
    }
}
