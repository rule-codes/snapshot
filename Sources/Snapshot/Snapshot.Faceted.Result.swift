extension Snapshot.Faceted {

    @frozen public struct Result {
        public let primary: Output
        public let facets: [Snapshot.Facet<Never, Output>.Output]

        public init(
            primary: Output,
            facets: [Snapshot.Facet<Never, Output>.Output]
        ) {
            self.primary = primary
            self.facets = facets
        }
    }
}

extension Snapshot.Faceted.Result: Swift.Equatable where Input: Swift.Equatable, Output: Swift.Equatable {}
extension Snapshot.Faceted.Result: Swift.Hashable where Input: Swift.Hashable, Output: Swift.Hashable {}
