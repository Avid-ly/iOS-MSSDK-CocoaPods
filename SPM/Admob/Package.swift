// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MSSDKAdMob",
    platforms: [.iOS(.v13)],
    products: [
        .library(name: "MSSDKAdMob", targets: ["MSSDKAdMob"]),
    ],
    dependencies: [
        .package(url: "https://github.com/Avid-ly/iOS-MSSDK-CocoaPods.git", exact: "5.0.1"),
        .package(url: "https://github.com/googleads/swift-package-manager-google-mobile-ads.git", exact: "13.3.0"),
        // Constrain otherwise floating transitive versions to the QA Podfile.lock.
        .package(url: "https://github.com/googleads/swift-package-manager-google-user-messaging-platform.git", exact: "3.1.0"),
        .package(url: "https://github.com/ironsource-mobile/Unity-Ad-Quality-Swift-Package", exact: "9.5.1"),
        .package(url: "https://github.com/bidmachine/OMSDK-Appodeal-iOS-Package", exact: "1.6.3"),
        .package(url: "https://github.com/googleads/googleads-mobile-ios-mediation-applovin.git", exact: "13.6.300"),
        .package(url: "https://github.com/googleads/googleads-mobile-ios-mediation-chartboost.git", exact: "9.12.001"),
        .package(url: "https://github.com/googleads/googleads-mobile-ios-mediation-meta.git", exact: "6.21.101"),
        .package(url: "https://github.com/googleads/googleads-mobile-ios-mediation-dtexchange.git", exact: "8.4.701"),
        .package(url: "https://github.com/googleads/googleads-mobile-ios-mediation-inmobi.git", exact: "11.3.000"),
        .package(url: "https://github.com/googleads/googleads-mobile-ios-mediation-ironsource.git", exact: "9.4.10001"),
        .package(url: "https://github.com/googleads/googleads-mobile-ios-mediation-unity.git", exact: "4.18.100"),
        .package(url: "https://github.com/googleads/googleads-mobile-ios-mediation-liftoffmonetize.git", exact: "7.7.400"),
        .package(url: "https://github.com/googleads/googleads-mobile-ios-mediation-pangle.git", exact: "8.1.00600"),
        .package(url: "https://github.com/googleads/googleads-mobile-ios-mediation-mintegral.git", exact: "8.1.500"),
        .package(url: "https://github.com/googleads/googleads-mobile-ios-mediation-bidmachine.git", exact: "3.7.100"),
    ],
    targets: [
        // GoogleMobileAdsMediationMoloco 4.6.1.1.1 references this 4.6.1.1 archive.
        .binaryTarget(
            name: "MolocoAdapter",
            url: "https://dl.google.com/googleadmobadssdk/mediation/ios/Moloco/MolocoAdapter-4.6.1.1.zip",
            checksum: "a0ddd7d329641f2309831bcf35e30fcc4e4913234fb6ee85626d4240841b1e32"
        ),
        // MolocoSDKiOS 4.6.1 was re-signed and the upstream Git tag moved.
        // Pin the official archive directly. Its device and simulator binaries match the pod.
        .binaryTarget(
            name: "MolocoSDK",
            url: "https://s3.amazonaws.com/moloco-ios-build/moloco-sdk/MolocoSDK-4.6.1.zip",
            checksum: "224a0a4487b62158c19dc8493f8df406bdb4ff49ef88ab32ccb5c2365fccbdf4"
        ),
        .target(
            name: "MSSDKAdMob",
            dependencies: [
                .product(name: "MSSDK", package: "iOS-MSSDK-CocoaPods"),
                .product(name: "GoogleMobileAds", package: "swift-package-manager-google-mobile-ads"),
                .product(name: "GoogleUserMessagingPlatform", package: "swift-package-manager-google-user-messaging-platform"),
                .product(name: "AdQuality", package: "Unity-Ad-Quality-Swift-Package"),
                .product(name: "OMSDK_Appodeal", package: "OMSDK-Appodeal-iOS-Package"),
                .product(name: "AppLovinAdapterTarget", package: "googleads-mobile-ios-mediation-applovin"),
                .product(name: "ChartboostAdapterTarget", package: "googleads-mobile-ios-mediation-chartboost"),
                .product(name: "MetaAdapterTarget", package: "googleads-mobile-ios-mediation-meta"),
                .product(name: "DTExchangeAdapterTarget", package: "googleads-mobile-ios-mediation-dtexchange"),
                .product(name: "InMobiAdapterTarget", package: "googleads-mobile-ios-mediation-inmobi"),
                .product(name: "IronSourceAdapterTarget", package: "googleads-mobile-ios-mediation-ironsource"),
                .product(name: "UnityAdapterTarget", package: "googleads-mobile-ios-mediation-unity"),
                .product(name: "LiftoffMonetizeAdapterTarget", package: "googleads-mobile-ios-mediation-liftoffmonetize"),
                .product(name: "PangleAdapterTarget", package: "googleads-mobile-ios-mediation-pangle"),
                .product(name: "MintegralAdapterTarget", package: "googleads-mobile-ios-mediation-mintegral"),
                .target(name: "MolocoAdapter"),
                .target(name: "MolocoSDK"),
                .product(name: "BidMachineAdapterTarget", package: "googleads-mobile-ios-mediation-bidmachine"),
            ]
        ),
    ]
)
