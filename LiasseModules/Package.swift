// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "LiasseModules",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(name: "SharedApp", targets: ["SharedApp"]),
        .library(name: "Database", targets: ["Database"]),
        .library(name: "API", targets: ["API"]),
        .library(name: "Model", targets: ["Model"]),
        .library(name: "Sync", targets: ["Sync"]),
        .library(name: "UICore", targets: ["UICore"]),
        .library(name: "UIHome", targets: ["UIHome"]),
        .library(name: "UILibrary", targets: ["UILibrary"]),
        .library(name: "UIPreferences", targets: ["UIPreferences"]),
        .library(name: "UIStats", targets: ["UIStats"]),
        .library(name: "UIGame", targets: ["UIGame"]),
        .library(name: "UIScanner", targets: ["UIScanner"])
    ],
    targets: [
        .target(
            name: "SharedApp",
            path: "sharedapp/Sources"
        ),
        .target(
            name: "Database",
            path: "data/database/Sources"
        ),
        .target(
            name: "API",
            path: "api/Sources"
        ),
        .target(
            name: "Model",
            dependencies: ["Database", "API", "SharedApp"],
            path: "data/model/Sources"
        ),
        .testTarget(
            name: "ModelTests",
            dependencies: ["Model", "Database", "SharedApp"],
            path: "data/model/Tests"
        ),
        .target(
            name: "Sync",
            dependencies: ["Database", "API", "SharedApp", "Model"],
            path: "sync/Sources"
        ),
        .target(
            name: "UICore",
            dependencies: ["SharedApp", "Model"],
            path: "ui/core/Sources",
            resources: [.process("Resources")]
        ),
        .featureTarget(name: "UIHome", path: "ui/home/Sources"),
        .featureTarget(name: "UILibrary", path: "ui/library/Sources", resources: [.process("Resources")]),
        .testTarget(
            name: "UILibraryTests",
            dependencies: ["UILibrary", "Model", "SharedApp"],
            path: "ui/library/Tests"
        ),
        .featureTarget(name: "UIPreferences", path: "ui/preferences/Sources"),
        .featureTarget(name: "UIStats", path: "ui/stats/Sources"),
        .featureTarget(name: "UIGame", path: "ui/game/Sources"),
        .featureTarget(name: "UIScanner", path: "ui/scanner/Sources")
    ]
)

extension Target {
    static func featureTarget(name: String, path: String, resources: [Resource]? = nil) -> Target {
        .target(
            name: name,
            dependencies: ["UICore", "Model", "SharedApp"],
            path: path,
            resources: resources
        )
    }
}
