import Difference
import Snapshot
import Testing

@Suite
struct `Snapshot Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
    @Suite struct Integration {}
}

extension `Snapshot Tests`.Unit {
    @Test
    func `representations round trip text and bytes`() {
        let text = Snapshot.Representation<String>.text
        let bytes = Snapshot.Representation<[UInt8]>.bytes

        #expect(text.decode(text.encode("héllo")) == "héllo")
        #expect(bytes.decode(bytes.encode([0, 1, 255])) == [0, 1, 255])
    }

    @Test
    func `equal values have no difference`() {
        let comparison = Snapshot.Comparison<String>.equality()

        #expect(comparison.difference("same", "same") == nil)
        #expect(comparison.difference("old", "new")?.summary == "Snapshot values differ")
    }

    @Test
    func `line comparison retains ordered changes`() {
        let difference = Snapshot.Comparison<String>.lines.difference(
            "first\nold\nlast",
            "first\nnew\nlast"
        )

        #expect(
            difference?.lines == [
                .context("first"),
                .removed("old"),
                .added("new"),
                .context("last"),
            ]
        )
        #expect(difference?.description.contains("-old") == true)
        #expect(difference?.description.contains("+new") == true)
    }

    @Test
    func `a difference is written as its summary and then its marked lines`() {
        let bare = Snapshot.Difference(summary: "Binary content differs")
        let lined = Snapshot.Difference(
            summary: "1 removed, 1 added",
            lines: [.context("first"), .removed("old"), .added("new")]
        )

        #expect(bare.description == "Binary content differs")
        #expect(lined.description == "1 removed, 1 added\n first\n-old\n+new")
    }

    @Test
    func `normalizations and redactions compose in order`() {
        let trim = Snapshot.Normalization<String> { $0.replacing(" ", with: "") }
        let lowercase = Snapshot.Normalization<String> { $0.lowercased() }
        let secrets = Snapshot.Redaction<String> { $0.replacing("token", with: "[secret]") }
        let names = Snapshot.Redaction<String> { $0.replacing("alice", with: "[name]") }

        #expect(trim.followed(by: lowercase).apply("  VALUE  ") == "value")
        #expect(secrets.followed(by: names).apply("alice token") == "[name] [secret]")
    }
}

extension `Snapshot Tests`.`Edge Case` {
    @Test
    func `empty text and terminal newline remain distinguishable`() {
        let difference = Snapshot.Comparison<String>.lines.difference("", "\n")

        #expect(difference != nil)
        #expect(difference?.lines.contains(.added("")) == true)
    }

    @Test
    func `structural changes retain path components`() {
        let change = Snapshot.Difference.Change.modified(
            path: ["users", "0", "name"],
            old: "Alice",
            new: "Bob"
        )
        let difference = Snapshot.Difference(summary: "Name changed", changes: [change])

        #expect(difference.changes == [change])
    }
}

extension `Snapshot Tests`.Integration {
    @Test(.timeLimit(.minutes(1)))
    func `strategy composition captures normalized redacted output`() async throws {
        let strategy = Snapshot.Strategy<String, String>.lines
            .pullback { (value: Int) in " value: \(value) " }
            .normalizing(.init { $0.replacing(" ", with: "") })
            .redacting(.init { $0.replacing("42", with: "[number]") })

        #expect(try await strategy.capture(42) == "value:[number]")
        #expect(strategy.suffix == "txt")
    }

    @Test(.timeLimit(.minutes(1)))
    func `faceted capture evaluates primary and named strategies`() async throws {
        let lines = Snapshot.Strategy<String, String>.lines
        let faceted = Snapshot.Faceted(
            primary: lines,
            facets: [
                Snapshot.Facet(name: "lowercase", strategy: lines.pullback { $0.lowercased() })
            ]
        )

        let result = try await faceted.capture("VALUE")

        #expect(result.primary == "VALUE")
        #expect(result.facets.map(\.name) == ["lowercase"])
        #expect(result.facets.map(\.value) == ["value"])
    }
}

private final class Box {
    var value: Int
    init(_ value: Int) { self.value = value }
}

extension `Snapshot Tests`.Integration {
    @Test(.timeLimit(.minutes(1)))
    func `a strategy takes an input that is not Sendable`() async throws {
        let strategy = Snapshot.Strategy<Box, String>.description().pullback { (box: Box) in
            "\(box.value)"
        }
        #expect(try await strategy.capture(Box(7)) == "7")
    }
}

private struct Named: CustomStringConvertible, CustomDebugStringConvertible {
    var description: String { "described" }
    var debugDescription: String { "debugged" }
}

extension `Snapshot Tests`.Unit {
    @Test(.timeLimit(.minutes(1)))
    func `text and bytes strategies keep their input and name their difference`() async throws {
        let text = Snapshot.Strategy<String, String>.text
        let bytes = Snapshot.Strategy<[UInt8], [UInt8]>.bytes

        #expect(try await text.capture("héllo") == "héllo")
        #expect(text.suffix == "txt")
        #expect(text.comparison.difference("old", "new")?.summary == "Text content differs")
        #expect(try await bytes.capture([0, 255]) == [0, 255])
        #expect(bytes.suffix == "bin")
        #expect(bytes.comparison.difference([0], [1])?.summary == "Binary content differs")
    }

    @Test(.timeLimit(.minutes(1)))
    func `description strategies capture the description each asks for`() async throws {
        let described: Snapshot.Strategy<Named, String> = .description()
        let debugged: Snapshot.Strategy<Named, String> = .debugDescription()
        let reflected: Snapshot.Strategy<Int?, String> = .description()

        #expect(try await described.capture(Named()) == "described")
        #expect(try await debugged.capture(Named()) == "debugged")
        #expect(try await reflected.capture(7) == "Optional(7)")
    }

    @Test(.timeLimit(.minutes(1)))
    func `the dump strategy captures the structure of a value`() async throws {
        let dump = Snapshot.Strategy<[Int], String>.dump

        #expect(try await dump.capture([7]) == "▿ 1 element\n  - 7\n")
    }

    @Test(.timeLimit(.minutes(1)))
    func `a synchronous capture becomes the strategy's capture`() async throws {
        let double: @Sendable (Int) -> String = { "\($0 * 2)" }
        let strategy = Snapshot.Strategy<Int, String>(
            suffix: nil,
            representation: .text,
            comparison: .lines,
            capture: double
        )

        #expect(try await strategy.capture(21) == "42")
        #expect(strategy.suffix == nil)
    }
}

extension `Snapshot Tests`.Unit {
    @Test(.timeLimit(.minutes(1)))
    func `a capture that fails gives its error through every composition`() async {
        let error = Snapshot.Error("no text for 7")
        let failing = Snapshot.Strategy<Int, String>(suffix: nil, representation: .text, comparison: .lines) {
            (_: Int) throws(Snapshot.Error) -> String in throw error
        }
        let composed = failing.pullback { (value: Int) in value + 1 }.normalizing(.init { $0 }).redacting(.init { $0 })
        let faceted = Snapshot.Faceted(
            primary: Snapshot.Strategy<Int, String>.description(),
            facets: [Snapshot.Facet(name: "failing", strategy: composed)]
        )

        await #expect(throws: error) { try await composed.capture(7) }
        await #expect(throws: error) { _ = try await faceted.capture(7) }
        #expect("\(error)" == "no text for 7")
    }
}
