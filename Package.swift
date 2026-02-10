// swift-tools-version:6.1
import PackageDescription

let package = Package(
    name: "swift-notifications",
    platforms: [
        .macOS(.v13),
    ],
    products: [
        .executable(name: "swift-notifications", targets: ["swift-notifications"]),
    ],
    dependencies: [
        .package(url: "https://github.com/modelcontextprotocol/swift-sdk.git", from: "0.10.0"),
    ],
    targets: [
        .executableTarget(
            name: "swift-notifications",
            dependencies: [
                .product(name: "MCP", package: "swift-sdk"),
            ],
            exclude: ["Info.plist"],
            linkerSettings: [
                .unsafeFlags([
                    "-Xlinker", "-sectcreate",
                    "-Xlinker", "__TEXT",
                    "-Xlinker", "__info_plist",
                    "-Xlinker", "Sources/Info.plist",
                ]),
            ]
        ),
    ]
)
