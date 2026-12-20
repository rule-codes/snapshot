extension Snapshot.Strategy where Output == String {

    public static func description<Value: CustomStringConvertible & SendableMetatype>()
        -> Snapshot.Strategy<Value, String>
    {
        Snapshot.Strategy<Value, String>(
            suffix: "txt",
            representation: .text,
            comparison: .lines,
            capture: { (value: Value) async -> String in value.description }
        )
    }

    public static func debugDescription<Value: CustomDebugStringConvertible & SendableMetatype>()
        -> Snapshot.Strategy<Value, String>
    {
        Snapshot.Strategy<Value, String>(
            suffix: "txt",
            representation: .text,
            comparison: .lines,
            capture: { (value: Value) async -> String in value.debugDescription }
        )
    }
}

#if !hasFeature(Embedded)
    extension Snapshot.Strategy where Output == String {

        public static func description<Value>() -> Snapshot.Strategy<Value, String> {
            Snapshot.Strategy<Value, String>(
                suffix: "txt",
                representation: .text,
                comparison: .lines,
                capture: { (value: Value) async -> String in String(describing: value) }
            )
        }

        public static var dump: Self {
            Self(
                suffix: "txt",
                representation: .text,
                comparison: .lines,
                capture: { (input: Input) async -> String in
                    var output = ""
                    Swift.dump(input, to: &output)
                    return output
                }
            )
        }
    }
#endif
