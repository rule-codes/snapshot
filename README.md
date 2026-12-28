# snapshot

Use this package when you need to describe how a value becomes a snapshot and how two snapshots are compared, without committing to a test runner or to storage.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/snapshot", branch: "main")`
- `.product(name: "Snapshot", package: "snapshot")`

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
