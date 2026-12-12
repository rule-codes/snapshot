#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Snapshot
    import Testing

    extension Allocations {
        static let strategy = Snapshot.Strategy<Int, Int>(
            suffix: "txt",
            representation: Snapshot.Representation<Int>(encode: { _ in [] }, decode: { _ in 0 }),
            comparison: Snapshot.Comparison<Int>(difference: { _, _ in nil })
        )

        @Test
        func `A comparison by equality keeps the summary in one closure context`() {
            Self.record("Snapshot.Comparison.equality(summary:)", expected: 1) {
                Benchmark.consume(Snapshot.Comparison<Int>.equality())
            }
        }

        @Test
        func `The text and bytes strategies keep one closure context for their comparison`() {
            Self.record("Snapshot.Strategy.text", expected: 1) { Benchmark.consume(Snapshot.Strategy<String, String>.text) }
            Self.record("Snapshot.Strategy.bytes", expected: 1) { Benchmark.consume(Snapshot.Strategy<[UInt8], [UInt8]>.bytes) }
        }

        @Test
        func `The identity capture of a generic strategy keeps one closure context`() {
            Self.record("Snapshot.Strategy.init(suffix:representation:comparison:)", expected: 1) {
                Benchmark.consume(
                    Snapshot.Strategy<Int, Int>(
                        suffix: "txt",
                        representation: Self.strategy.representation,
                        comparison: Self.strategy.comparison
                    )
                )
            }
        }

        @Test
        func `A synchronous capture is kept in one closure context`() {
            Self.record("Snapshot.Strategy.init(suffix:representation:comparison:capture:)", expected: 1) {
                Benchmark.consume(
                    Snapshot.Strategy<Int, Int>(
                        suffix: "txt",
                        representation: Self.strategy.representation,
                        comparison: Self.strategy.comparison,
                        capture: { (value: Int) -> Int in value }
                    )
                )
            }
        }

        @Test
        func `Each derived strategy keeps one closure context`() {
            let normalization = Snapshot.Normalization<Int> { $0 }
            let redaction = Snapshot.Redaction<Int> { $0 }
            Self.record("Snapshot.Strategy.pullback(_:)", expected: 1) {
                Benchmark.consume(Self.strategy.pullback { (value: Int) -> Int in value })
            }
            Self.record("Snapshot.Strategy.normalizing(_:)", expected: 1) { Benchmark.consume(Self.strategy.normalizing(normalization)) }
            Self.record("Snapshot.Strategy.redacting(_:)", expected: 1) { Benchmark.consume(Self.strategy.redacting(redaction)) }
            Self.record("Snapshot.Normalization.followed(by:)", expected: 1) { Benchmark.consume(normalization.followed(by: normalization)) }
            Self.record("Snapshot.Redaction.followed(by:)", expected: 1) { Benchmark.consume(redaction.followed(by: redaction)) }
        }
    }
#endif
