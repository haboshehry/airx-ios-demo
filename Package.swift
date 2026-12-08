// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AirXDemo",
    platforms: [.iOS(.v17)],
    products: [
        .executable(name: "AirXDemo", targets: ["AirXDemo"])
    ],
    targets: [
        .executableTarget(
            name: "AirXDemo",
            path: "Sources/AirXDemo"
        )
    ]
)
