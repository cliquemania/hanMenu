// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "hanMenu",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "hanMenu",
            path: "Sources/hanMenu",
            linkerSettings: [
                .unsafeFlags([
                    "-Xlinker", "-sectcreate",
                    "-Xlinker", "__TEXT",
                    "-Xlinker", "__info_plist",
                    "-Xlinker", "Resources/Info.plist"
                ])
            ]
        )
    ]
)
