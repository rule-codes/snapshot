extension Snapshot.Facet {

    @frozen public struct Output {
        public let name: String
        public let value: Value

        public init(name: String, value: Value) {
            self.name = name
            self.value = value
        }
    }
}

extension Snapshot.Facet.Output: Swift.Equatable where Input: Swift.Equatable, Value: Swift.Equatable {}
extension Snapshot.Facet.Output: Swift.Hashable where Input: Swift.Hashable, Value: Swift.Hashable {}
