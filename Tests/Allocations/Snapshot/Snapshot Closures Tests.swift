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

        @Test
        func `A synchronous capture wrapped for the async field keeps one closure context`() {
            Self.record(
                "Snapshot.Strategy.init(suffix: String?, representation: Representation<Output>, comparison: Comparison<Output>, capture: (Input) throws(Snapshot.Error) -> Output)",
                expected: 1
            ) {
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

        @Test(.timeLimit(.minutes(1)))
        func `Capturing through a faceted strategy builds one array of outputs`() async {
            let faceted = Snapshot.Faceted<Int, Int>(
                primary: Self.strategy,
                facets: [Snapshot.Facet<Int, Int>(name: "facet", strategy: Self.strategy)]
            )
            await Self.record("Snapshot.Faceted.capture(_:)", expected: 1) {
                do { Benchmark.consume(try await faceted.capture(0)) } catch {}
            }
        }

        @Test
        func `The description and dump strategies keep one closure context`() {
            Self.record("Snapshot.Strategy.description()", expected: 1) {
                Benchmark.consume(Snapshot.Strategy<Int, String>.description() as Snapshot.Strategy<Int, String>)
            }
            Self.record("Snapshot.Strategy.dump", expected: 1) { Benchmark.consume(Snapshot.Strategy<Int, String>.dump) }
        }

        @Test
        func `The description strategy of a value with a description keeps one closure context`() {
            Self.record(
                "Snapshot.Strategy.description() where Output == String, Value: CustomStringConvertible & SendableMetatype",
                expected: 1
            ) {
                Benchmark.consume(Snapshot.Strategy<Int, String>.description() as Snapshot.Strategy<Int, String>)
            }
        }

        @Test
        func `The debug description strategy keeps one closure context`() {
            Self.record("Snapshot.Strategy.debugDescription()", expected: 1) {
                Benchmark.consume(Snapshot.Strategy<String, String>.debugDescription() as Snapshot.Strategy<String, String>)
            }
        }

        @Test
        func `A faceted result holds its outputs without allocating`() {
            let outputs: [Snapshot.Facet<Never, Int>.Output] = []
            Self.record("Snapshot.Faceted.Result.init(primary:facets:)", expected: 0) {
                Benchmark.consume(Snapshot.Faceted<Int, Int>.Result(primary: 0, facets: outputs))
            }
        }
    }
#endif
