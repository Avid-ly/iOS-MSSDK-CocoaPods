// swift-tools-version: 6.0
import PackageDescription
import Foundation

// The pod's SDK.zip contains two XCFrameworks. SwiftPM needs one per archive.
// The QA archive is produced locally from the original, unmodified framework.
let panglePath = "LocalArtifacts/PAGAdSDK-8.1.0.8.xcframework.zip"
let pangle = FileManager.default.fileExists(
    atPath: URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent(panglePath).path
) ? Target.binaryTarget(name: "PAGAdSDK", path: panglePath)
  : Target.binaryTarget(
        name: "PAGAdSDK",
        url: "https://github.com/Avid-ly/iOS-MSSDK-Ironsource-SPM/releases/download/5.0.1/PAGAdSDK-8.1.0.8.xcframework.zip",
        checksum: "d190dfdb539527a8740a28cdcb7d1e77c891e75900da6c6866d7822c31b67e48"
    )

// Except for Bigo, these SwiftPM tags point to the same .0 adapter ZIPs as the QA pods.
// The final .1 changes the package identity of their LevelPlay dependency.
let adapters: [(network: String, version: Version)] = [
    ("AppLovin", "5.7.1"),   // IronSourceAppLovinAdapter 5.7.0.0
    ("Facebook", "5.3.1"),   // IronSourceFacebookAdapter 5.3.0.0
    ("Fyber", "5.8.1"),      // IronSourceFyberAdapter 5.8.0.0
    ("AdMob", "5.10.1"),     // IronSourceAdMobAdapter 5.10.0.0
    ("Mintegral", "5.18.1"), // IronSourceMintegralAdapter 5.18.0.0
    ("UnityAds", "5.8.1"),   // IronSourceUnityAdsAdapter 5.8.0.0
    ("Vungle", "5.10.1"),    // IronSourceVungleAdapter 5.10.0.0
    ("BidMachine", "5.7.1"), // IronSourceBidMachineAdapter 5.7.0.0
    // The official pair embeds BigoADSRes.bundle without a host copy phase.
    ("Bigo", "5.14.0"),      // BigoADS 6.3.0
]

let package = Package(
    name: "MSSDKIronSource",
    platforms: [.iOS(.v13)],
    products: [
        .library(name: "MSSDKIronSource", targets: ["MSSDKIronSource"]),
    ],
    dependencies: [
        .package(url: "https://github.com/Avid-ly/iOS-MSSDK-CocoaPods.git", exact: "5.0.1"),
        .package(url: "https://github.com/ironsource-mobile/LevelPlay-Swift-Package", exact: "9.4.1"),
        .package(url: "https://github.com/InMobi/InMobiSDK-Swift-Package", exact: "11.3.0"),
        .package(url: "https://github.com/appmetrica/appmetrica-sdk-ios", exact: "6.3.0"),
        .package(url: "https://github.com/googleads/swift-package-manager-google-user-messaging-platform", exact: "3.1.0"),
        .package(url: "https://github.com/ironsource-mobile/Unity-Ad-Quality-Swift-Package", exact: "9.5.1"),
        .package(url: "https://github.com/bidmachine/OMSDK-Appodeal-iOS-Package", exact: "1.6.3"),
    ] + adapters.map {
        .package(
            url: "https://github.com/ironsource-mobile/LevelPlay-\($0.network)-Adapter-Swift-Package.git",
            exact: $0.version
        )
    },
    targets: [
        pangle,
        // The TikTokBusinessSDK framework is identical in all three CocoaPods archives.
        .binaryTarget(
            name: "TikTokBusinessSDK",
            url: "https://sf16-fe-tos-sg.i18n-pglstatp.com/obj/pangle-sdk-static-va/8.1.0.6/TikTokBusinessSDK.xcframework.zip",
            checksum: "37a4b32d7ae7eaf9874222690107c73ce55a69f0d878fc186a8c73ce3b842110"
        ),
        .target(
            name: "MSSDKIronSource",
            dependencies: [
                .product(name: "MSSDK", package: "iOS-MSSDK-CocoaPods"),
                .product(name: "UnityMediationSDK", package: "LevelPlay-Swift-Package"),
                .product(name: "GoogleUserMessagingPlatform", package: "swift-package-manager-google-user-messaging-platform"),
                .product(name: "AdQuality", package: "Unity-Ad-Quality-Swift-Package"),
                .product(name: "OMSDK_Appodeal", package: "OMSDK-Appodeal-iOS-Package"),
                .target(name: "ISChartboostAdapter"),
                .target(name: "ChartboostSDK"),
                .target(name: "ISInMobiAdapter"),
                .product(name: "InMobiSDK", package: "InMobiSDK-Swift-Package"),
                .target(name: "ISPangleAdapter"),
                .target(name: "PAGAdSDK"),
                .target(name: "TikTokBusinessSDK"),
                .target(name: "ISYandexAdapter"),
                .target(name: "YandexMobileAds"),
                .product(name: "AppMetricaCore", package: "appmetrica-sdk-ios"),
                .product(name: "AppMetricaLibraryAdapter", package: "appmetrica-sdk-ios"),
                .product(name: "AppMetricaAdSupport", package: "appmetrica-sdk-ios"),
                .product(name: "AppMetricaIDSync", package: "appmetrica-sdk-ios"),
            ] + adapters.map {
                .product(
                    name: "\($0.network)Adapter",
                    package: "LevelPlay-\($0.network)-Adapter-Swift-Package"
                )
            },
            resources: [
                .copy("Resources/MobileAdsBundle.bundle"),
                .copy("Resources/PAGAdSDK.bundle"),
            ],
            linkerSettings: [
                .linkedLibrary("c++"),
                .linkedLibrary("c++abi"),
                .linkedLibrary("sqlite3"),
                .linkedFramework("AppTrackingTransparency"),
                .linkedFramework("SafariServices"),
                .linkedFramework("CoreLocation"),
                .linkedFramework("Network"),
            ]
        ),
        // Use the exact adapter binaries selected by the CocoaPods specs.
        .binaryTarget(
            name: "ISChartboostAdapter",
            url: "https://raw.githubusercontent.com/ironsource-mobile/iOS-adapters/master/chartboost-adapter/5.4.0/ISChartboostAdapter5.4.0.zip",
            checksum: "3695885d7ba0527373c5b48f90516b883b508d2aaaf60ff3da6e7289d77bd014"
        ),
        .binaryTarget(
            name: "ISInMobiAdapter",
            url: "https://raw.githubusercontent.com/ironsource-mobile/iOS-adapters/master/inmobi-adapter/5.7.0/ISInMobiAdapter5.7.0.zip",
            checksum: "87f5926ac5d2e4689b7fd185241401fa84db29d7090e1f004e62fabfe592ed78"
        ),
        .binaryTarget(
            name: "ISPangleAdapter",
            url: "https://raw.githubusercontent.com/ironsource-mobile/iOS-adapters/master/pangle-adapter/5.28.0/ISPangleAdapter5.28.0.zip",
            checksum: "621815d7a37438ecf75024a25a45d243c904734f739fdba22dd8b06fb9fc769d"
        ),
        .binaryTarget(
            name: "ISYandexAdapter",
            url: "https://raw.githubusercontent.com/ironsource-mobile/iOS-adapters/master/yandex-adapter/5.9.0/ISYandexAdapter5.9.0.zip",
            checksum: "e55b7a9d6ef728a0ff8b4030027e136ae9aafadc59d9d5cf1d1de8ac74b0ecf1"
        ),
        .binaryTarget(
            name: "ChartboostSDK",
            url: "https://s3.amazonaws.com/chartboost/sdk/9.12.0/Chartboost-iOS-9.12.0.zip",
            checksum: "8a611fed3d3e76be3faf13ffcfda6703c90abcbf415d610a6270d515dc9ae271"
        ),
        // Yandex's full SwiftPM package constrains unrelated adapters to old
        // SDKs. The pod uses only this binary and the four AppMetrica products.
        .binaryTarget(
            name: "YandexMobileAds",
            url: "https://ads-mobile-sdk.s3.yandex.net/Yandex/YandexMobileAds/8.1.0/cocoapods/63490008-49c2-477e-beb0-3d6d01c71bde.zip",
            checksum: "7ab7663c6f80056d3c89699abe0a29915b51b037364af5e0b4ffa03f1c8bbfae"
        ),
    ]
)
