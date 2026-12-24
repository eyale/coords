// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CoordsKit",
    platforms: [.iOS(.v17), .watchOS(.v10), .macOS(.v14)],
    products: [
        .library(name: "CoordsDomain", targets: ["CoordsDomain"]),
        .library(name: "CoordsData", targets: ["CoordsData"]),
        .library(name: "CoordsPresentation", targets: ["CoordsPresentation"]),
        .library(name: "CoordsDesign", targets: ["CoordsDesign"])
    ],
    targets: [
        .target(name: "CoordsDomain"),
        .target(name: "CoordsData", dependencies: ["CoordsDomain"]),
        .target(name: "CoordsPresentation", dependencies: ["CoordsDomain"]),
        .target(name: "CoordsDesign"),
        .testTarget(name: "CoordsDomainTests", dependencies: ["CoordsDomain"]),
        .testTarget(name: "CoordsDataTests", dependencies: ["CoordsData", "CoordsDomain"]),
        .testTarget(name: "CoordsPresentationTests", dependencies: ["CoordsPresentation", "CoordsData", "CoordsDomain"])
    ]
)
