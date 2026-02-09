// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Currency_calculator",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/nicklockwood/Expression", from: "0.13.0"),
        .package(url: "https://github.com/sindresorhus/KeyboardShortcuts", from: "2.0.0"),
    ],
    targets: [
        .executableTarget(
            name: "Currency_calculator",
            dependencies: ["Expression", "KeyboardShortcuts"],
            path: "Currency_calculator",
            exclude: ["Resources"]
        ),
    ]
)
