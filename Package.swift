// swift-tools-version: 6.4

import PackageDescription

let swiftSettings = [.treatAllWarnings(as: .error), .strictMemorySafety()] as [SwiftSetting]

let package = Package(
  name: "martlet", platforms: [.macOS("27.0.0")],
  products: [.executable(name: "martlet-compiler", targets: ["compiler"])],
  dependencies: [
    .package(url: "https://github.com/apple/swift-argument-parser", from: "1.0.0"),
    .package(url: "https://github.com/apple/swift-collections", from: "1.0.0"),
    .package(url: "https://github.com/apple/swift-system", from: "1.7.0"),
    .package(url: "https://github.com/martlet-lang/llvm-swift", from: "1.0.0"),
  ],
  targets: [
    .executableTarget(
      name: "compiler",
      dependencies: [
        .product(name: "ArgumentParser", package: "swift-argument-parser"),
        .product(name: "SystemPackage", package: "swift-system"),
        .product(name: "LLVM", package: "llvm-swift"), "Lexing", "Parsing", "SemanticAnalysis",
        "Tokens", "Syntax", "Semantics",
      ], swiftSettings: swiftSettings),
    .target(
      name: "Lexing",
      dependencies: [.product(name: "SystemPackage", package: "swift-system"), "Tokens"],
      swiftSettings: swiftSettings),
    .target(
      name: "Parsing",
      dependencies: [.product(name: "SystemPackage", package: "swift-system"), "Tokens", "Syntax"],
      swiftSettings: swiftSettings),
    .target(
      name: "SemanticAnalysis",
      dependencies: [
        .product(name: "OrderedCollections", package: "swift-collections"),
        .product(name: "SystemPackage", package: "swift-system"), "Tokens", "Syntax", "Semantics",
      ], swiftSettings: swiftSettings),
    .target(
      name: "Tokens", dependencies: [.product(name: "SystemPackage", package: "swift-system")],
      swiftSettings: swiftSettings),
    .target(name: "Syntax", dependencies: ["Tokens"], swiftSettings: swiftSettings),
    .target(name: "Semantics", dependencies: ["Tokens", "Syntax"], swiftSettings: swiftSettings),
  ])
