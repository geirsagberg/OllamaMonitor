// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "OllamaMonitor",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "OllamaMonitor"),
        .testTarget(name: "OllamaMonitorTests", dependencies: ["OllamaMonitor"]),
    ]
)
