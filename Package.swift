// swift-tools-version: 6.0
//
// Swift Package Manager manifest for the React Native SDK.
// CocoaPods stays the default: this file is ignored by `pod install`.
//
// React Native 0.87+ links a library that ships its own Package.swift through
// `<app>/ios/build/generated/autolinking/libs/<SwiftName>`. The React package
// paths below are relative to that link and match the hand-authored library
// contract. This package does not resolve with `swift build` inside this repo.

import Foundation
import PackageDescription

let packageRoot = URL(fileURLWithPath: Context.packageDirectory)
  .resolvingSymlinksInPath()

func npmPackageName() -> String {
  let url = packageRoot.appendingPathComponent("package.json")
  guard
    let data = try? Data(contentsOf: url),
    let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
    let name = json["name"] as? String,
    !name.isEmpty
  else {
    return "vwo-fme-react-native-sdk"
  }
  return name
}

// Same brand split as react-native.config.js and the two podspecs.
let useWingify = npmPackageName() == "wingify-fme-react-native-sdk"
let productName = useWingify ? "WingifyFmeReactNativeSdk" : "VwoFmeReactNativeSdk"
let nativeProductName = useWingify ? "Wingify-FME" : "VWO-FME"
let nativeDefine = useWingify ? "FME_NATIVE_WINGIFY_SDK" : "FME_NATIVE_VWO_SDK"

// Exact tag for this React Native SDK release. Same version as the podspecs.
// `exact` rejects every other tag, including newer releases of vwo-fme-ios-sdk.
let nativeIosSdkVersion: PackageDescription.Version = "1.70.0"

// SwiftPM cannot compile Swift and Objective-C++ in one target. The
// RCT_EXTERN_MODULE registration stays in a sibling clang target and is
// linked into the same library product.
let bridgeTargetName = "\(productName)Bridge"

let package = Package(
  name: productName,
  platforms: [.iOS("15.1")],
  products: [
    .library(name: productName, targets: [productName, bridgeTargetName])
  ],
  dependencies: [
    .package(name: "ReactNative", path: "../../../../xcframeworks"),
    .package(name: "React-GeneratedCode", path: "../../../ios"),
    .package(
      url: "https://github.com/wingify/vwo-fme-ios-sdk.git",
      exact: nativeIosSdkVersion
    ),
  ],
  targets: [
    .target(
      name: productName,
      dependencies: [
        .product(name: "ReactHeaders", package: "ReactNative"),
        .product(name: "ReactNativeHeaders", package: "ReactNative"),
        .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
        .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
        .product(name: nativeProductName, package: "vwo-fme-ios-sdk"),
      ],
      path: "ios",
      exclude: ["FmeReactNativeSdk-Bridging-Header.h", "objc"],
      swiftSettings: [
        .define("RCT_NEW_ARCH_ENABLED"),
        .define(nativeDefine),
      ],
      linkerSettings: [
        .linkedFramework("Foundation"),
        .linkedFramework("UIKit"),
      ]
    ),
    .target(
      name: bridgeTargetName,
      dependencies: [
        .product(name: "ReactHeaders", package: "ReactNative"),
        .product(name: "ReactNativeHeaders", package: "ReactNative"),
        .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
        .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
        .target(name: productName),
      ],
      path: "ios/objc",
      publicHeadersPath: "include",
      cSettings: [
        .define("RCT_NEW_ARCH_ENABLED", to: "1"),
      ],
      cxxSettings: [
        .define("RCT_NEW_ARCH_ENABLED", to: "1"),
        .define("DEBUG", .when(configuration: .debug)),
        .define("NDEBUG", .when(configuration: .release)),
      ]
    )
  ]
)
