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

**Use native components.** Tabs, navigation, search, input fields, lists, forms, alerts, sheets and icons use the
native SwiftUI/iOS components, not custom copies of the Android design. Build a custom component only when no native
one fits, and ask first. See [CODE_STYLE.md](CODE_STYLE.md#native-components-first).

## Project structure

The project is split into modules that mirror the Android app's Gradle modules
([YroslavNykolyshyn/Liasse-App](https://github.com/YroslavNykolyshyn/Liasse-App)), so the same feature lives in the
same place on both platforms.

| Folder                         | Swift module    | Android module    | Purpose                                        |
|---------------------------|-----------------|-------------------|------------------------------------------------|
| `app/`                    | `Liasse` (app)  | `:app`            | App entry point, navigation, dependency wiring |
| `LiasseModules/sharedapp/`      | `SharedApp`     | `:sharedapp`      | Logger, network and lifecycle abstractions     |
| `LiasseModules/data/database/`  | `Database`      | `:data:database`  | Local storage                                  |
| `LiasseModules/api/`            | `API`           | `:api`            | Google Books and Supabase clients              |
| `LiasseModules/data/model/`     | `Model`         | `:data:model`     | Domain models and repositories                 |
| `LiasseModules/sync/`           | `Sync`          | `:sync`           | Local ↔ cloud sync                             |
| `LiasseModules/ui/core/`        | `UICore`        | `:ui:core`        | Theme, shared widgets, navigation              |
| `LiasseModules/ui/home/`        | `UIHome`        | `:ui:home`        | Home screen, books in progress and to read     |
| `LiasseModules/ui/library/`     | `UILibrary`     | `:ui:library`     | Library list, add and edit book                |
| `LiasseModules/ui/preferences/` | `UIPreferences` | `:ui:preferences` | Settings and account                           |
| `LiasseModules/ui/stats/`       | `UIStats`       | `:ui:stats`       | Reading stats, goals, achievements             |
| `LiasseModules/ui/game/`        | `UIGame`        | `:ui:game`        | Book Flight game                               |
| `LiasseModules/ui/scanner/`     | `UIScanner`     | `:ui:scanner`     | ISBN barcode scanner                           |

Dependencies between modules follow the Android app:

- `Model` depends on `Database`, `API`, `SharedApp`.
- `Sync` depends on `Database`, `API`, `SharedApp`, `Model`.
- `UICore` depends on `SharedApp`, `Model`.
- Every `UI*` feature module depends on `UICore`, `Model`, `SharedApp`. Feature modules never depend on each other.
- The app depends on `SharedApp`, `Model`, `Sync`, `UICore` and every feature module.

### Build files

- **[LiasseModules/Package.swift](LiasseModules/Package.swift)**: the Swift package with every module. Add a new module here.
- **[project.yml](project.yml)**: the app target, generated into an Xcode project by
  [XcodeGen](https://github.com/yonaskolb/XcodeGen). The `.xcodeproj` is not committed.

To open the project:

```bash
brew install xcodegen
```

```bash
xcodegen generate
```

```bash
open Liasse.xcodeproj
```

Run `xcodegen generate` again after pulling changes to `project.yml` or adding files to `app/`.

## Tests

Tests use [Swift Testing](https://developer.apple.com/documentation/testing) and live next to their module
(for example `LiasseModules/data/model/Tests`). The package is iOS-only, so run them on a simulator:

```bash
cd LiasseModules && xcodebuild test -scheme LiasseModules-Package -destination 'platform=iOS Simulator,name=iPhone 16'
```

Use any simulator installed on your Mac in place of `iPhone 16`. In Xcode, open `LiasseModules/Package.swift` and press ⌘U.

## Logging

Log through the `AppLogger` protocol from `SharedApp` (implemented by `OSLogLogger`), not `print` or `os.Logger`
directly. Never log personal data: log ids and counts, not emails, names, titles or tokens.
