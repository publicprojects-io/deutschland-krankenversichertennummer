// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "deutschland-krankenversichertennummer-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsDeutschlandKrankenversichertennummer", targets: ["PublicProjectsDeutschlandKrankenversichertennummer"]),
    ],
    targets: [
        .target(name: "PublicProjectsDeutschlandKrankenversichertennummer", path: "implementations/swift/Sources/PublicProjectsDeutschlandKrankenversichertennummer"),
        .testTarget(name: "PublicProjectsDeutschlandKrankenversichertennummerTests", dependencies: ["PublicProjectsDeutschlandKrankenversichertennummer"], path: "implementations/swift/Tests/PublicProjectsDeutschlandKrankenversichertennummerTests"),
    ]
)
