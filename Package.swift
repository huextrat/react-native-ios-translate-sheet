// swift-tools-version: 6.0
import PackageDescription

// Swift Package Manager support for React Native's SwiftPM autolinking
// (react-native >= 0.87). CocoaPods users are unaffected; see IOSTranslateSheet.podspec.
// React Native's autolinker resolves this package through
// <app>/ios/build/generated/autolinking/libs/IOSTranslateSheet, so the dependency paths
// below are relative to that symlink, not to this package's install directory.
//
// SwiftPM cannot mix Swift and Objective-C++ in one target, and the SwiftUI /
// Translation code cannot be written in Objective-C, so the library is split in two:
// - IOSTranslateSheetSwift: the SwiftUI view, with no React dependency;
// - IOSTranslateSheet: the Fabric component (Objective-C++) and its generated code,
//   which declares the Swift class by hand under SWIFT_PACKAGE.
let swiftSources = [
    "IOSTranslateSheet.swift",
    "IOSTranslateSheetProvider.swift",
]

let package = Package(
    name: "IOSTranslateSheet",
    platforms: [.iOS("15.1")],
    products: [
        .library(name: "IOSTranslateSheet", targets: ["IOSTranslateSheet"]),
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
    ],
    targets: [
        .target(
            name: "IOSTranslateSheetSwift",
            path: "ios",
            sources: swiftSources,
            linkerSettings: [
                .linkedFramework("UIKit"),
                .linkedFramework("SwiftUI"),
            ]
        ),
        .target(
            name: "IOSTranslateSheet",
            dependencies: [
                .product(name: "ReactHeaders", package: "ReactNative"),
                .product(name: "ReactNativeHeaders", package: "ReactNative"),
                .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
                .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
                "IOSTranslateSheetSwift",
            ],
            path: ".",
            exclude: swiftSources.map { "ios/\($0)" } + [
                // CocoaPods only: legacy architecture view manager and Swift bridging header.
                "ios/IOSTranslateSheetViewManager.mm",
                "ios/IOSTranslateSheet-Bridging-Header.h",
            ],
            sources: ["ios"],
            publicHeadersPath: "ios",
            cSettings: [
                // SwiftPM autolinking is New Architecture only; CocoaPods gets
                // this from install_modules_dependencies.
                .define("RCT_NEW_ARCH_ENABLED", to: "1"),
            ],
            cxxSettings: [
                .define("RCT_NEW_ARCH_ENABLED", to: "1"),
                // Match the configuration-dependent C++ ABI of prebuilt React Native.
                .define("DEBUG", .when(configuration: .debug)),
                .define("NDEBUG", .when(configuration: .release)),
            ],
            linkerSettings: [
                .linkedFramework("UIKit"),
                .linkedFramework("Foundation"),
            ]
        ),
    ],
    swiftLanguageModes: [.v5],
    cxxLanguageStandard: .cxx20
)
