# snapshot

Use this package when you need to describe how a value becomes a snapshot and how two snapshots are compared, without committing to a test runner or to storage.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/snapshot", branch: "main")`
- `.product(name: "Snapshot", package: "snapshot")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Snapshot` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Snapshot

- `Snapshot` (enum)
- `Snapshot.Comparison` (struct)
- `Snapshot.Difference` (struct)
- `Snapshot.Difference.Change` (typealias)
- `Snapshot.Difference.Line` (enum)
- `Snapshot.Error` (struct)
- `Snapshot.Facet` (struct)
- `Snapshot.Facet.Output` (struct)
- `Snapshot.Faceted` (struct)
- `Snapshot.Faceted.Result` (struct)
- `Snapshot.Normalization` (struct)
- `Snapshot.Redaction` (struct)
- `Snapshot.Representation` (struct)
- `Snapshot.Strategy` (struct)
