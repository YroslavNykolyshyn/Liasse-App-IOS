# CLAUDE.md

Instructions for Claude (and every developer) working in this repository.

## About the project

**Liasse App iOS** is the new iOS app for Liasse. It matches our Android app feature for feature: the same capabilities, screens, flows and business logic, built natively for iOS.

- **Language:** Swift
- **UI:** SwiftUI
- **Platform:** iOS

When implementing a feature, use the Android app's behavior as the reference. Write idiomatic Swift/SwiftUI code, not a line-by-line port from Kotlin/Android.

## Required reading

Read and follow these documents before doing any work:

- **[BRANCHING.md](BRANCHING.md)**: how to create branches and merge changes (`main` is the release branch, `develop` is for development, `feature/*` and `bugfix/*` branch only from `develop`).
- **[CODE_STYLE.md](CODE_STYLE.md)**: Swift and SwiftUI code style. Follow it whenever you write or change code.
