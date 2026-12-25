# MSSDK · AdMob

适用于使用 AdMob 聚合的 iOS 游戏。支持 iOS 13 及以上。

## 在 Xcode 中接入

1. 选择 **File → Add Package Dependencies…**，粘贴下面的仓库地址。
2. 将唯一的产品 `MSSDKAdMob` 添加到调用 MSSDK 的游戏 Target。它会自动引入 MSSDK 5.0.1.0 和 Google Mobile Ads 13.3.0。
3. 在该 Target 的 **Other Linker Flags** 中保留 `$(inherited)` 和 `-ObjC`，让静态库的 Objective-C 分类也能被加载。
4. 按游戏的广告配置填写 [Google Mobile Ads 应用 ID](https://developers.google.com/admob/ios/quick-start) 及所用广告平台要求的 Info.plist 项。

```text
https://github.com/Avid-ly/iOS-MSSDK-Admob-SPM.git
```

同一个 Target 只接入这一套聚合。迁移时请移除通过 CocoaPods、手动拖入或其他 SPM 包重复引入的 MSSDK、聚合 SDK 和 Adapter。

## 检查接入

原有 MSSDK 初始化和广告调用方式保持不变。Objective-C 使用 `#import <MSSDK/MSSDK.h>`，Swift 使用 `import MSSDK`。在调试环境下调用 `[MSSDK sdkNetwork]`，预期返回 `Admob`。

## CocoaPods 测试版本

以下 12 个 Adapter 按 MSSDK 5.0.1.0 的 CocoaPods 版本列出。部分 SPM 标签写法不同，发布前会与 CocoaPods 的真机和模拟器二进制逐一比对。

| Adapter | CocoaPods 版本 |
| --- | --- |
| GoogleMobileAdsMediationAppLovin | 13.6.3.0 |
| GoogleMobileAdsMediationChartboost | 9.12.0.1.1 |
| GoogleMobileAdsMediationFacebook | 6.21.1.1 |
| GoogleMobileAdsMediationFyber | 8.4.7.1.1 |
| GoogleMobileAdsMediationInMobi | 11.3.0.0.1 |
| GoogleMobileAdsMediationIronSource | 9.4.1.0.1.1 |
| GoogleMobileAdsMediationUnity | 4.18.1.0 |
| GoogleMobileAdsMediationVungle | 7.7.4.0 |
| GoogleMobileAdsMediationPangle | 8.1.0.6.0 |
| GoogleMobileAdsMediationMintegral | 8.1.5.0 |
| GoogleMobileAdsMediationMoloco | 4.6.1.1.1 |
| GoogleMobileAdsMediationBidMachine | 3.7.1.0.1 |

核心库由 [MSSDK](https://github.com/Avid-ly/iOS-MSSDK-CocoaPods) 的 SPM 标签 `5.0.1` 提供。具体依赖见 [Package.swift](Package.swift)。
