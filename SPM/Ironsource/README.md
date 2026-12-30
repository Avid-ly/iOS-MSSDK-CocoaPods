# MSSDK · ironSource LevelPlay

适用于使用 ironSource LevelPlay 聚合的 iOS 游戏。支持 iOS 13 及以上。本包依赖 Google Mobile Ads 13.5.0，请使用 [Xcode 26.2 或更高版本](https://developers.google.com/admob/ios/rel-notes)。

Swift Package Manager 和 CocoaPods 共用 [`5.0.1` 标签](https://github.com/Avid-ly/iOS-MSSDK-Ironsource/tree/5.0.1)，分别读取 [Package.swift](Package.swift) 和 [MSSDKIronSource.podspec](MSSDKIronSource.podspec)。两种方式都会引入 MSSDK 5.0.1.0。

同一个 Target 只选用一种接入方式和一套聚合。迁移时移除原有的 MSSDK、聚合 SDK 和 Adapter，避免重复链接。

## 通过 Swift Package Manager 接入

1. 选择 **File → Add Package Dependencies…**，粘贴下面的仓库地址并选择版本 `5.0.1`。
2. 将唯一的产品 `MSSDKIronSource` 添加到调用 MSSDK 的游戏 Target。它会自动引入 MSSDK 5.0.1.0 和 LevelPlay 9.4.1。
3. 在该 Target 的 **Other Linker Flags** 中保留 `$(inherited)` 和 `-ObjC`，让静态库的 Objective-C 分类也能被加载。
4. 按游戏的广告配置填写 [Google Mobile Ads 应用 ID](https://developers.google.com/admob/ios/quick-start) 及所用广告平台要求的 Info.plist 项。

```text
https://github.com/Avid-ly/iOS-MSSDK-Ironsource.git
```

## 通过 CocoaPods 接入

聚合包尚未发布到 Avid-ly 的 Specs 索引，目前可直接从 Git 标签安装。请在 Podfile 中保留以下两个源，分别用于解析核心库 `MSSDK 5.0.1.0` 和第三方依赖。

```ruby
source 'https://github.com/Avid-ly/iOS-CocoaPods-Spec.git'
source 'https://github.com/CocoaPods/Specs.git'
platform :ios, '13.0'

target 'Game' do
  use_frameworks!
  pod 'MSSDKIronSource', :git => 'https://github.com/Avid-ly/iOS-MSSDK-Ironsource.git', :tag => '5.0.1'
end
```

将 `Game` 换成实际 Target 名。已有 Podfile 的项目可将 `pod` 声明加入现有 Target。运行 `pod install --repo-update` 后打开生成的 `.xcworkspace`，保留 `$(inherited)` 和 `-ObjC`，按广告平台要求配置 Info.plist。

聚合包发布到 Specs 索引后，可将上面的 `pod` 声明替换为 `pod 'MSSDKIronSource', '5.0.1'`。

CocoaPods 接入 12 个 Adapter，包含 Bigo Adapter 5.9.0.0 和 BigoADS 5.2.1。

## Swift Package Manager 的 Bigo 广告资源

本包自动引入 [LevelPlay Bigo Adapter 5.14.0](https://github.com/ironsource-mobile/LevelPlay-Bigo-Adapter-Swift-Package/blob/5.14.0/Package.swift) 和 [BigoADS 6.3.0](https://github.com/bigo-ads/BigoADS-Swift-Package/blob/6.3.0/README.md)。SPM 已链接 C++ 标准库。广告资源和隐私清单随 BigoADS.framework 一起打包，无需单独添加 Bigo 依赖或复制资源。

如果旧工程曾手动添加 `BigoADSRes.bundle` 或 Bigo 资源复制脚本，请移除旧副本及脚本，避免加载旧版素材。

## 检查接入

原有 MSSDK 初始化和广告调用方式保持不变。Objective-C 使用 `#import <MSSDK/MSSDK.h>`，Swift 使用 `import MSSDK`。在调试环境下调用 `[MSSDK sdkNetwork]`，预期返回 `Ironsource`。

## Swift Package Manager 与 CocoaPods 的版本对照

下表列出 CocoaPods 聚合包的 12 个 Adapter。SPM 包额外包含 Yandex，Bigo 使用上面的官方 SPM 配套版本。其余 11 个 Adapter 在发布前会逐一比对真机和模拟器二进制。

| Adapter | CocoaPods 版本 |
| --- | --- |
| IronSourceAppLovinAdapter | 5.7.0.0 |
| IronSourceChartboostAdapter | 5.4.0.0 |
| IronSourceFacebookAdapter | 5.3.0.0 |
| IronSourceFyberAdapter | 5.8.0.0 |
| IronSourceAdMobAdapter | 5.10.0.0 |
| IronSourceInMobiAdapter | 5.7.0.0 |
| IronSourceMintegralAdapter | 5.18.0.0 |
| IronSourcePangleAdapter | 5.28.0.0 |
| IronSourceUnityAdsAdapter | 5.8.0.0 |
| IronSourceVungleAdapter | 5.10.0.0 |
| IronSourceBidMachineAdapter | 5.7.0.0 |
| IronSourceBigoAdapter | 5.9.0.0 |

核心库由 [MSSDK](https://github.com/Avid-ly/iOS-MSSDK-CocoaPods) 的 SPM 标签 `5.0.1` 提供。具体依赖见 [Package.swift](Package.swift)。

Pangle 8.1.0.8 使用原厂框架和配套资源，见 [许可声明](Pangle-LICENSE.txt)。
