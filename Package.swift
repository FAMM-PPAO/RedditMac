// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "RedditMac",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "RedditMac", targets: ["RedditMac"]),
    ],
    targets: [
        // Pure Foundation logic (routing, link policy). No UI, easy to test.
        .target(name: "RedditCore"),
        // The SwiftUI + WebKit app.
        .executableTarget(
            name: "RedditMac",
            dependencies: ["RedditCore"]
        ),
        .testTarget(
            name: "RedditCoreTests",
            dependencies: ["RedditCore"]
        ),
    ]
)
