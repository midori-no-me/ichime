# Contributing

## Platform conditionals

For platform conditionals with two branches, put the tvOS-specific code under `#if os(tvOS)` and the default implementation under `#else`.

## Swift package dependencies

Pin every remote dependency declared in a `Package.swift` manifest with `exact:` (for example, `exact: "1.7.8"`). When updating dependencies, regenerate the affected `Package.resolved` files.
