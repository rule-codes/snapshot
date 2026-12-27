import _Concurrency

extension Snapshot {

    @frozen public struct Faceted<Input, Output: Sendable> {
        public let primary: Strategy<Input, Output>
        public let facets: [Facet<Input, Output>]

        public init(
            primary: Strategy<Input, Output>,
            facets: [Facet<Input, Output>]
        ) {
            self.primary = primary
            self.facets = facets
        }
    }
}

extension Snapshot.Faceted {
    public func capture(_ input: Input) async throws(Snapshot.Error) -> Result {
        var outputs: [Snapshot.Facet<Never, Output>.Output] = []
        for facet in facets {
            outputs.append(
                Snapshot.Facet<Never, Output>.Output(
                    name: facet.name,
                    value: try await facet.strategy.capture(input)
                )
            )
        }
        return Result(primary: try await primary.capture(input), facets: outputs)
    }
}
