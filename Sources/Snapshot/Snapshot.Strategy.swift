import _Concurrency

extension Snapshot {

    @frozen public struct Strategy<Input, Output: Sendable> {
        public let suffix: String?
        public let representation: Representation<Output>
        public let comparison: Comparison<Output>
        public let capture: @Sendable (Input) async throws(Snapshot.Error) -> Output

        public init(
            suffix: String?,
            representation: Representation<Output>,
            comparison: Comparison<Output>,
            capture: @escaping @Sendable (Input) throws(Snapshot.Error) -> Output
        ) {
            self.suffix = suffix
            self.representation = representation
            self.comparison = comparison
            self.capture = { input async throws(Snapshot.Error) in try capture(input) }
        }

        public init(
            suffix: String?,
            representation: Representation<Output>,
            comparison: Comparison<Output>,
            capture: @escaping @Sendable (Input) async throws(Snapshot.Error) -> Output
        ) {
            self.suffix = suffix
            self.representation = representation
            self.comparison = comparison
            self.capture = capture
        }
    }
}

extension Snapshot.Strategy {
    public func pullback<NewInput>(
        _ transform: @escaping @Sendable (NewInput) -> Input
    ) -> Snapshot.Strategy<NewInput, Output> {
        Snapshot.Strategy<NewInput, Output>(
            suffix: suffix,
            representation: representation,
            comparison: comparison,
            capture: { newInput async throws(Snapshot.Error) in try await capture(transform(newInput)) }
        )
    }

    public func normalizing(_ normalization: Snapshot.Normalization<Output>) -> Self {
        Self(
            suffix: suffix,
            representation: representation,
            comparison: comparison,
            capture: { input async throws(Snapshot.Error) in normalization.apply(try await capture(input)) }
        )
    }

    public func redacting(_ redaction: Snapshot.Redaction<Output>) -> Self {
        Self(
            suffix: suffix,
            representation: representation,
            comparison: comparison,
            capture: { input async throws(Snapshot.Error) in redaction.apply(try await capture(input)) }
        )
    }
}

extension Snapshot.Strategy where Input == Output {
    public init(
        suffix: String?,
        representation: Snapshot.Representation<Output>,
        comparison: Snapshot.Comparison<Output>
    ) {
        self.suffix = suffix
        self.representation = representation
        self.comparison = comparison
        self.capture = { $0 }
    }
}
