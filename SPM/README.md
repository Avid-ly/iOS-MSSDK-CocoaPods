# MSSDK 聚合包发布

核心包继续使用仓库根目录的 `Package.swift`、`MSSDK.podspec` 和 `Framework/MSSDK/MSSDK.xcframework`。在本目录维护三个聚合包，运行 `python3 SPM/release.py sync` 将各自的 `Package.swift`、同名 Podspec 和配套文件同步到对应发布仓库。

| 配置目录 | 与 CocoaPods-Xcode 同级的发布仓库 | SPM 产品 / Pod 名 | 主 SDK | Adapter |
| --- | --- | --- | --- | --- |
| [Admob](Admob) | iOS-MSSDK-Admob | MSSDKAdMob | Google Mobile Ads 13.3.0 | 12 |
| [Max](Max) | iOS-MSSDK-Max | MSSDKMax | AppLovin 13.6.2 | 14 |
| [Ironsource](Ironsource) | iOS-MSSDK-Ironsource | MSSDKIronSource | LevelPlay 9.4.1 | SPM 13，CocoaPods 12 |

三个聚合的 CocoaPods 和 SPM 版本均为 `5.0.1`，分别复用各聚合仓库已有的 Git 标签 `5.0.1`。核心库在 CocoaPods 中固定为 `MSSDK 5.0.1.0`，在 SwiftPM 中固定为核心仓库标签 `5.0.1`，两者对应同一份 MSSDK 5.0.1.0 Build 1。每个游戏 Target 只用一种包管理器接入一套聚合。具体接入步骤见各目录 README。

仓库改名后，已接入的 SwiftPM 工程可将依赖地址更新为上表中的仓库地址。若在 `Package.swift` 中按仓库名引用产品，请同步更新 `.product` 的 `package` 参数，例如 `.product(name: "MSSDKMax", package: "iOS-MSSDK-Max")`。同一工程只保留一个地址。

MAX 与 IronSource 的 `5.0.1` 标签中，`Package.swift` 已使用新仓库地址下载 Pangle 附件，分别为 [MAX 的 PAGAdSDK 8.0.0.8](https://github.com/Avid-ly/iOS-MSSDK-Max/releases/download/5.0.1/PAGAdSDK-8.0.0.8.xcframework.zip) 和 [IronSource 的 PAGAdSDK 8.1.0.8](https://github.com/Avid-ly/iOS-MSSDK-Ironsource/releases/download/5.0.1/PAGAdSDK-8.1.0.8.xcframework.zip)。

## CocoaPods 聚合

三个 Podspec 只声明对 `MSSDK`、主 SDK 和各 Adapter 的依赖，并内嵌 MIT 许可证文本。CocoaPods 通过原厂 Pod 引入二进制和资源，跳过仓库中供 SwiftPM 使用的 `Sources/` 和 Release 附件。升级时按 QA 记录更新 Podspec 中的直接依赖，并核对 `Podfile.lock` 中的间接依赖。

三个仓库的 `5.0.1` 标签均已包含对应的 Podspec，可直接通过 Git 标签安装。Podfile 需保留两个 Specs 源，Avid-ly 提供核心库 `MSSDK 5.0.1.0`，CocoaPods 公共源提供第三方依赖。以 MAX 为例，将 `Game` 换成实际 Target 名后运行 `pod install --repo-update`。

```ruby
source 'https://github.com/Avid-ly/iOS-CocoaPods-Spec.git'
source 'https://github.com/CocoaPods/Specs.git'
platform :ios, '13.0'

target 'Game' do
  use_frameworks!
  pod 'MSSDKMax', :git => 'https://github.com/Avid-ly/iOS-MSSDK-Max.git', :tag => '5.0.1'
end
```

本地测试时可将 Target 中的聚合声明替换为以下两行。示例假设 Podfile 与这几个仓库同级。

```ruby
pod 'MSSDK', :path => './CocoaPods-Xcode'
pod 'MSSDKMax', :path => './iOS-MSSDK-Max'
```

三个聚合包尚未发布到 Specs 索引。后续按 [CocoaPods Specs 发布流程](https://guides.cocoapods.org/making/private-cocoapods.html) 将三份 Podspec 分别放入 [iOS-CocoaPods-Spec](https://github.com/Avid-ly/iOS-CocoaPods-Spec) 的下列位置即可，无需重新打标签或运行 `release.py publish`。

```text
MSSDKAdMob/5.0.1/MSSDKAdMob.podspec
MSSDKMax/5.0.1/MSSDKMax.podspec
MSSDKIronSource/5.0.1/MSSDKIronSource.podspec
```

索引发布后，保留上述两个 Specs 源，即可将 Git 声明替换为 `pod 'MSSDKMax', '5.0.1'`。CocoaPods 会从索引读取 Podspec，再按其中的 `s.source` 获取对应仓库的 `5.0.1` 标签。

## 验证基准

[qa-5.0.1.0.json](qa-5.0.1.0.json) 记录各聚合的 Pod 版本、官方 SPM 对应版本、独立 ZIP 的 SHA-256 和每个 Adapter 的真机与模拟器二进制 SHA-256。基准取自 5.0.1.0 的 Podfile 和三套解析记录。AdMob 使用 5.0.1.0 分支的锁文件，MAX 使用本次工作区的锁文件，IronSource 使用提交 `617e610` 中与该 Podfile 逐项相符的 13 个 Adapter 锁定记录。发布脚本直接使用此快照，打包时不读取源码仓库。

- AdMob 和 MAX 的 Google Mobile Ads 均为 13.3.0。IronSource 的 AdMob Adapter 要求 13.5.0，按 [Google 官方说明](https://developers.google.com/admob/ios/rel-notes) 使用 Xcode 26.2 或更高版本。
- 同一份原厂 Adapter ZIP 可能对应不同的 Pod 版本、SPM 标签和文件名，按实际二进制核验。缺少同版 SPM 标签时直接引用原厂 ZIP 和 SHA-256。底层网络 SDK 按版本号核对。Meta 6.21.1 的 SPM 包为静态库，CocoaPods 缓存为动态库。Vungle 7.7.3 和 7.7.4 的 SPM 包为动态库，CocoaPods 缓存为静态库。Adapter 的 SHA-256 校验不代表底层 SDK 文件也逐字节相同。
- MAX 和 IronSource 分别使用 Ads-Global 8.0.0.8 和 8.1.0.8。两份原厂 SDK.zip 都包含两个 XCFramework。PAGAdSDK 独立压缩，保留原厂签名。TikTokBusinessSDK 使用原厂单框架下载地址，其内容与这两个版本附带的框架逐文件相同。
- IronSource 的 SPM 包包括 Yandex 8.1.0 及其 AppMetrica 6.3.0 依赖。MAX 的 Bigo 保持 5.1.2。
- 仅 IronSource 的 Bigo 使用独立版本。CocoaPods 基准保留 Adapter 5.9.0.0 和 BigoADS 5.2.1。SPM 固定 [Adapter 5.14.0](https://github.com/ironsource-mobile/LevelPlay-Bigo-Adapter-Swift-Package/blob/5.14.0/Package.swift) 和 [BigoADS 6.3.0](https://github.com/bigo-ads/BigoADS-Swift-Package/blob/6.3.0/README.md)，从框架自动加载资源。基准中的 `pins` 记录 SPM 版本，`spmOverrides` 单独记录该 Adapter 的两份二进制校验值。其它 38 个 Adapter 继续对照 CocoaPods 测试基准。

## 同步与验证

在 CocoaPods-Xcode 根目录运行。同步需要 Python 3 和 SwiftPM。验证需要 Apple Silicon、Xcode、支持 iPhone 16 的 iOS 模拟器以及 Ruby 的 `xcodeproj`。

```sh
python3 SPM/prepare_pangle.py
python3 SPM/release.py sync
for name in Admob Max Ironsource; do
    swift package --package-path "../iOS-MSSDK-$name" resolve || exit 1
done
python3 SPM/release.py audit
ruby SPM/verify.rb
```

`prepare_pangle.py` 校验原厂包和单框架 ZIP 的 SHA-256，将产物放在各聚合仓库的 `LocalArtifacts/`，该目录不提交到 Git。已有原厂 ZIP 可传 `--archive-dir`，文件名按 `8.0.0.8-SDK.zip` 和 `8.1.0.8-SDK.zip` 命名。仅验证 AdMob 时跳过此步骤。其余命令可以在末尾加 `Admob`、`Max` 或 `Ironsource` 单独处理。

`sync` 同步清单、接入说明、链接文件、资源与许可。检测到冲突时先合并目标仓库内的本地更改。`check` 比对同步文件和 SPM 依赖声明。`audit` 还会检查 SwiftPM 实际解析版本及 Adapter 的两份切片，升级时须以新一轮 QA 确认的版本重建基准。

`verify.rb` 使用临时游戏工程编译 Swift 和 Objective-C 调用。模拟器会核对聚合、每个 Adapter 的类名及 IronSource 的 Bigo 和 Yandex 资源，随后用 `-ObjC` 创建未签名的真机 Release 归档，并检查 IronSource 中 Bigo 的脚本、图片、隐私清单和资源包数量。MSSDK 通过类名发现聚合，`AdapterLinks.c` 为静态库保留类引用，不执行初始化。正式发版前还需验证实际广告加载、展示、关闭、奖励、收入及隐私授权。

## SPM 发布

三个聚合仓库均已有 `5.0.1` 标签。以未来发布 MAX `5.0.2` 为例，先将 `Max/MSSDKMax.podspec` 的 `s.version` 更新为 `5.0.2`，同步并验证两种接入方式。脚本会提交、打标签并推送，`--tag` 不会自动改写 Podspec。发布 MAX 和 IronSource 前需使用 GitHub CLI 登录，并确认第三方资源的分发许可。上传 Release 附件需要目标仓库的 Release 写权限。

```sh
python3 SPM/release.py publish Max --tag 5.0.2
```

脚本先校验版本及二进制，再原子推送所选聚合仓库的 main 和新标签。MAX 与 IronSource 的 PAGAdSDK ZIP 托管在各自的 `5.0.1` GitHub Release 中，后续版本可复用这些附件。发布后，从没有 `LocalArtifacts` 的干净游戏工程复核下载与接入。只推送 Git 文件而缺少 Release 附件会导致远程用户缺少 Pangle。

推送失败时先核对本地提交、标签和远端状态。若 Git 推送成功但 Release 上传失败，保留原标签，在对应仓库中通过 GitHub CLI 将已验证的 ZIP 补到 5.0.1 Release。聚合发版不修改 MSSDK 核心 Build 和原有标签。
