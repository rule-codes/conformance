# conformance

Use this package in the tests of a type that conforms to a protocol of the standard library, to check the laws that the compiler does not: that == holds both ways round, for example.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/conformance", branch: "main")`
- `.product(name: "Conformance", package: "conformance")`

## Products

- `Conformance` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Conformance

- `Conformance` (enum)
- `Conformance.Coding` (enum)
- `Conformance.Collection` (enum)
- `Conformance.Enumeration` (enum)
- `Conformance.Equality` (enum)
- `Conformance.Hashing` (enum)
- `Conformance.Order` (enum)
- `Conformance.Representation` (enum)
- `Conformance.Sequence` (enum)
- `Conformance.Violation` (struct)
