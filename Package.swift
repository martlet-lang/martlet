// swift-tools-version: 6.4

import PackageDescription

let swiftSettings =
  [
    .treatAllWarnings(as: .error), .strictMemorySafety(), .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("MemberImportVisibility"),
  ] as [SwiftSetting]

let package = Package(
  name: "martlet", platforms: [.macOS("27.0.0")],
  products: [.executable(name: "martlet-compiler", targets: ["compiler"])],
  dependencies: [
    .package(url: "https://github.com/apple/swift-argument-parser", from: "1.0.0"),
    .package(url: "https://github.com/apple/swift-system", from: "1.7.0"),
    .package(url: "https://github.com/martlet-lang/llvm-swift", branch: "main"),
  ],
  targets: [
    .executableTarget(
      name: "compiler",
      dependencies: [
        .product(name: "ArgumentParser", package: "swift-argument-parser"),
        .product(name: "SystemPackage", package: "swift-system"),
        .product(name: "LLVM", package: "llvm-swift"), "Lexing", "Tokens",
      ], swiftSettings: swiftSettings),
    .target(
      name: "Lexing",
      dependencies: [.product(name: "SystemPackage", package: "swift-system"), "Tokens"],
      swiftSettings: swiftSettings),
    .target(
      name: "Tokens", dependencies: [.product(name: "SystemPackage", package: "swift-system")],
      swiftSettings: swiftSettings),
  ])
