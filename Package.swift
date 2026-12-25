// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NeumorphicUIKit",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "NeumorphicUIKit", targets: ["NeumorphicUIKit"]),
    ],
    targets: [
        .target(name: "NeumorphicUIKit"),
        // The demo is built but not shipped: a target (not a product), so CI compiles it and
        // catches any drift from the library's API, while apps that depend on the library
        // never pull it in. The test target depends on it only to make `swift test` /
        // `xcodebuild test` compile it.
        .target(
            name: "DemoApp",
            dependencies: ["NeumorphicUIKit"],
            path: "Examples/DemoApp",
            exclude: ["README.md"]),
        .testTarget(
            name: "NeumorphicUIKitTests",
            dependencies: ["NeumorphicUIKit", "DemoApp"]),
    ]
)
