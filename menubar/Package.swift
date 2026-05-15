// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LittleKef",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "LittleKef",
            path: "Sources",
            resources: [
                .copy("ChicagoKare-Regular.ttf"),
                .copy("palm-tree.png")
            ]
        )
    ]
)
