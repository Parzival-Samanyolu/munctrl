// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "MUNApp",
    platforms: [
        .macOS(.v11)
    ],
    targets: [
        .systemLibrary(
            name: "CSQLite",
            path: "Sources/CSQLite"
        ),
        .executableTarget(
            name: "MUNApp",
            dependencies: ["CSQLite"],
            path: "Sources/MUNApp"
        )
    ]
)
