extension Snapshot.Strategy where Output == String {

    public static func description<Value: CustomStringConvertible & SendableMetatype>()
        -> Snapshot.Strategy<Value, String>
    {
        Snapshot.Strategy<String, String>.lines.pullback { $0.description }
    }

    public static func debugDescription<Value: CustomDebugStringConvertible & SendableMetatype>()
        -> Snapshot.Strategy<Value, String>
    {
        Snapshot.Strategy<String, String>.lines.pullback { $0.debugDescription }
    }
}

#if !hasFeature(Embedded)
    extension Snapshot.Strategy where Output == String {

        public static func description<Value>() -> Snapshot.Strategy<Value, String> {
            Snapshot.Strategy<String, String>.lines.pullback { String(describing: $0) }
        }

        public static var dump: Self {
            Self(
                suffix: "txt",
                representation: .text,
                comparison: .lines,
                capture: { (input: Input) -> String in
                    var output = ""
                    Swift.dump(input, to: &output)
                    return output
                }
            )
        }
    }
#endif
