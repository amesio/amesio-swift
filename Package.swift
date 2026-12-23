// swift-tools-version: 6.0

// Amesio Swift SDK: https://github.com/amesio/amesio-swift
// Documentation: https://amesio.com/business/docs/sdks/swift
//
// The repository publishes no version tags; depend on its main branch:
//   .package(url: "https://github.com/amesio/amesio-swift.git", branch: "main")

import PackageDescription

let package = Package(
    name: "AmesioSdk",
    platforms: [
        .macOS(.v13),
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "Amesio",
            targets: ["Amesio"]
        )
    ],
    targets: [
        .target(
            name: "Amesio",
            path: "Sources/Amesio"
        )
    ],
    swiftLanguageModes: [.v6]
)
