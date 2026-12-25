// swift-tools-version: 5.9
import PackageDescription
import Foundation

// The pod's SDK.zip contains two XCFrameworks. SwiftPM needs one per archive.
// The QA archive is produced locally from the original, unmodified framework.
let panglePath = "LocalArtifacts/PAGAdSDK-8.0.0.8.xcframework.zip"
let pangle = FileManager.default.fileExists(
    atPath: URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent(panglePath).path
) ? Target.binaryTarget(name: "PAGAdSDK", path: panglePath)
  : Target.binaryTarget(
        name: "PAGAdSDK",
        url: "https://github.com/Avid-ly/iOS-MSSDK-Max-SPM/releases/download/5.0.1/PAGAdSDK-8.0.0.8.xcframework.zip",
        checksum: "b17d175d0c3b89fec8f1d499859189f79181fcf299aa78ad64435de39a7c4249"
    )

let package = Package(
    name: "MSSDKMax",
    platforms: [.iOS(.v13)],
    products: [
        .library(name: "MSSDKMax", targets: ["MSSDKMax"]),
    ],
    dependencies: [
        .package(url: "https://github.com/Avid-ly/iOS-MSSDK-CocoaPods.git", exact: "5.0.1"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package.git", exact: "13.6.2"),

        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-Meta.git", exact: "6210100.0.0"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-Fyber.git", exact: "8040700.0.0"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-InMobi.git", exact: "11030000.0.0"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-UnityAds.git", exact: "4180100.0.0"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-Liftoff.git", exact: "7070300.0.0"),
        // Both MAX Google adapters use the same SDK. The QA lock has AdQuality 9.10.0.
        .package(url: "https://github.com/googleads/swift-package-manager-google-mobile-ads.git", exact: "13.3.0"),
        .package(url: "https://github.com/googleads/swift-package-manager-google-user-messaging-platform.git", exact: "3.1.0"),
        .package(url: "https://github.com/ironsource-mobile/Unity-Ad-Quality-Swift-Package", exact: "9.10.0"),
        .package(url: "https://github.com/Mintegral-official/MintegralAdSDK-Swift-Package.git", exact: "8.1.3"),
        .package(url: "https://github.com/bidmachine/BidMachine-SPM.git", exact: "3.6.1"),
    ],
    targets: [
        pangle,
        // The TikTokBusinessSDK framework is identical in all three CocoaPods archives.
        .binaryTarget(
            name: "TikTokBusinessSDK",
            url: "https://sf16-fe-tos-sg.i18n-pglstatp.com/obj/pangle-sdk-static-va/8.1.0.6/TikTokBusinessSDK.xcframework.zip",
            checksum: "37a4b32d7ae7eaf9874222690107c73ce55a69f0d878fc186a8c73ce3b842110"
        ),
        .binaryTarget(
            name: "BigoADS",
            url: "https://static-fed-oss.adsbigo.com/bigoads-framework/BigoADS_50102_84.zip",
            checksum: "409659cd4db163ff0ea52e4fbbb5b667bb9f6830b2d63be71eb13f126d60280f"
        ),
        .binaryTarget(
            name: "AppLovinMediationGoogleAdapter",
            url: "https://artifacts.applovin.com/ios/com/applovin/mediation/google-adapter/AppLovinMediationGoogleAdapter-13.3.0.0.zip",
            checksum: "b7f1bef78cd5cae57e0460f6bb569585d98a89d743cfcbc43b88f10b8bbbccaa"
        ),
        .binaryTarget(
            name: "AppLovinMediationGoogleAdManagerAdapter",
            url: "https://artifacts.applovin.com/ios/com/applovin/mediation/googleadmanager-adapter/AppLovinMediationGoogleAdManagerAdapter-13.3.0.0.zip",
            checksum: "434925fd6c8930536f34248af0fd5ae6562d4d535f2d5e6fcdd65df7fc3cb654"
        ),
        .binaryTarget(
            name: "AppLovinMediationIronSourceAdapter",
            url: "https://artifacts.applovin.com/ios/com/applovin/mediation/ironsource-adapter/AppLovinMediationIronSourceAdapter-9.4.1.0.0.zip",
            checksum: "0723f90bcc8a46cc3d897bd96765732f66b21a3fa05e16b4cd178ea6780042ac"
        ),
        .binaryTarget(
            name: "AppLovinMediationChartboostAdapter",
            url: "https://artifacts.applovin.com/ios/com/applovin/mediation/chartboost-adapter/AppLovinMediationChartboostAdapter-9.12.0.0.zip",
            checksum: "7c2b8f83473373b49a962b706b67155cbb52cb5d4d8089caf52324392c2cbb9f"
        ),
        .binaryTarget(
            name: "AppLovinMediationByteDanceAdapter",
            url: "https://artifacts.applovin.com/ios/com/applovin/mediation/bytedance-adapter/AppLovinMediationByteDanceAdapter-8.0.0.8.0.zip",
            checksum: "0e3d21709761ca67b2e001c9e27a6e2137b1df8e6de657d3557e6cbb58864d03"
        ),
        .binaryTarget(
            name: "AppLovinMediationMintegralAdapter",
            url: "https://artifacts.applovin.com/ios/com/applovin/mediation/mintegral-adapter/AppLovinMediationMintegralAdapter-8.1.3.0.0.zip",
            checksum: "81353c63934888d57af4b7777efebebbb5f1a508c19e1f5c942e05538d2e16e6"
        ),
        .binaryTarget(
            name: "AppLovinMediationBidMachineAdapter",
            url: "https://artifacts.applovin.com/ios/com/applovin/mediation/bidmachine-adapter/AppLovinMediationBidMachineAdapter-3.6.1.0.0.zip",
            checksum: "d6be261a96010f486008526a06dbd45c075c61f0250735335c4feb67f3295faf"
        ),
        .binaryTarget(
            name: "AppLovinMediationMolocoAdapter",
            url: "https://artifacts.applovin.com/ios/com/applovin/mediation/moloco-adapter/AppLovinMediationMolocoAdapter-4.6.1.1.zip",
            checksum: "75f9ac986127939a0f8342a46a01f20400edb80330c05c2a47b70759b53bc994"
        ),
        .binaryTarget(
            name: "AppLovinMediationBigoAdsAdapter",
            url: "https://artifacts.applovin.com/ios/com/applovin/mediation/bigoads-adapter/AppLovinMediationBigoAdsAdapter-5.1.2.0.zip",
            checksum: "4bd9ae8ca9cc3acdb117666a3cfbdec57c5943f72da660b5d8969c3cc15b489d"
        ),
        .binaryTarget(
            name: "IronSource",
            url: "https://raw.githubusercontent.com/ironsource-mobile/iOS-sdk/master/9.4.1/IronSource9.4.1.zip",
            checksum: "bbf6c7fa509a346ca126082a711ff30eeebfa0b557098d2b5c1e470f40626fe7"
        ),
        .binaryTarget(
            name: "ChartboostSDK",
            url: "https://s3.amazonaws.com/chartboost/sdk/9.12.0/Chartboost-iOS-9.12.0.zip",
            checksum: "8a611fed3d3e76be3faf13ffcfda6703c90abcbf415d610a6270d515dc9ae271"
        ),
        .binaryTarget(
            name: "MolocoSDK",
            url: "https://s3.amazonaws.com/moloco-ios-build/moloco-sdk/MolocoSDK-4.6.1.zip",
            checksum: "224a0a4487b62158c19dc8493f8df406bdb4ff49ef88ab32ccb5c2365fccbdf4"
        ),
        .target(
            name: "MSSDKMax",
            dependencies: [
                .product(name: "MSSDK", package: "iOS-MSSDK-CocoaPods"),
                .product(name: "AppLovinSDK", package: "AppLovin-MAX-Swift-Package"),
                .target(name: "AppLovinMediationGoogleAdapter"),
                .target(name: "AppLovinMediationGoogleAdManagerAdapter"),
                .target(name: "AppLovinMediationIronSourceAdapter"),
                .product(name: "AppLovinMediationFacebookAdapter", package: "AppLovin-MAX-Swift-Package-Meta"),
                .target(name: "AppLovinMediationChartboostAdapter"),
                .product(name: "AppLovinMediationFyberAdapter", package: "AppLovin-MAX-Swift-Package-Fyber"),
                .product(name: "AppLovinMediationInMobiAdapter", package: "AppLovin-MAX-Swift-Package-InMobi"),
                .product(name: "AppLovinMediationUnityAdsAdapter", package: "AppLovin-MAX-Swift-Package-UnityAds"),
                .product(name: "AppLovinMediationVungleAdapter", package: "AppLovin-MAX-Swift-Package-Liftoff"),
                .target(name: "AppLovinMediationByteDanceAdapter"),
                .target(name: "AppLovinMediationMintegralAdapter"),
                .target(name: "AppLovinMediationBidMachineAdapter"),
                .target(name: "AppLovinMediationMolocoAdapter"),
                .target(name: "AppLovinMediationBigoAdsAdapter"),
                .product(name: "GoogleMobileAds", package: "swift-package-manager-google-mobile-ads"),
                .product(name: "GoogleUserMessagingPlatform", package: "swift-package-manager-google-user-messaging-platform"),
                .product(name: "AdQuality", package: "Unity-Ad-Quality-Swift-Package"),
                .product(name: "MintegralAdSDK", package: "MintegralAdSDK-Swift-Package"),
                .product(name: "BidMachine", package: "BidMachine-SPM"),
                .target(name: "IronSource"),
                .target(name: "ChartboostSDK"),
                .target(name: "MolocoSDK"),
                .target(name: "PAGAdSDK"),
                .target(name: "TikTokBusinessSDK"),
                .target(name: "BigoADS"),
            ],
            resources: [.copy("Resources/PAGAdSDK.bundle")],
            linkerSettings: [
                .linkedFramework("AppTrackingTransparency"),
                .linkedFramework("CoreLocation"),
                .linkedFramework("CoreML"),
                .linkedFramework("DeviceCheck"),
                .linkedFramework("JavaScriptCore"),
                .linkedLibrary("sqlite3"),
                .linkedLibrary("c++abi"),
            ]
        ),
    ]
)
