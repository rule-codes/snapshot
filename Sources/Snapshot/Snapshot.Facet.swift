extension Snapshot {

    @frozen public struct Facet<Input, Value: Sendable>: Sendable {
        public let name: String
        public let strategy: Strategy<Input, Value>

        public init(name: String, strategy: Strategy<Input, Value>) {
            self.name = name
            self.strategy = strategy
        }
    }
}
