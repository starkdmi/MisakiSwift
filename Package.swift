// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "MisakiSwift",
  platforms: [
    .iOS(.v18), .macOS(.v15)
  ],
  products: [
    // No explicit `type:`. A library that names one takes the choice away from
    // every consumer, and `.dynamic` in particular is unsafe for this package:
    // MisakiSwift links MLX, MLXNN, MLXUtilsLibrary and ZIPFoundation, so a dylib
    // carries its own copies of their Objective-C classes. Any host that also links
    // MLX - which is every reason to use a Kokoro G2P library - then loads two sets
    // of the same classes and the runtime says so:
    //
    //   objc[...]: Class _TtC5MLXNN8Upsample is implemented in both
    //   libMisakiSwift.dylib and <host>. This may cause spurious casting failures
    //   and mysterious crashes.
    //
    // It does. In AudioToolSwift it segfaults the XCTest process partway through a
    // run, and produces a CLI that links but cannot launch because MLX.framework is
    // not on its rpath. Omitting `type:` lets SwiftPM link it statically into each
    // consumer, which resolves both.
    .library(
      name: "MisakiSwift",
      targets: ["MisakiSwift"]
    ),
  ],
  dependencies: [
    .package(url: "https://github.com/ml-explore/mlx-swift", from: "0.29.1"),
    .package(url: "https://github.com/mlalma/MLXUtilsLibrary.git", from: "0.0.6")
  ],
  targets: [
    .target(
      name: "MisakiSwift",
      dependencies: [
        .product(name: "MLX", package: "mlx-swift"),
        .product(name: "MLXNN", package: "mlx-swift"),
        .product(name: "MLXUtilsLibrary", package: "MLXUtilsLibrary")
     ],
     resources: [
      .copy("../../Resources/")
     ]
    ),
    .testTarget(
      name: "MisakiSwiftTests",
      dependencies: ["MisakiSwift"]
    ),
  ]
)
