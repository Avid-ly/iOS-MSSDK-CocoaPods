# MSSDK 聚合包发布

核心包继续使用仓库根目录的 `Package.swift` 和 `Framework/MSSDK/MSSDK.xcframework`。在这个目录维护三个聚合包，将配置同步到同级的独立 Git 仓库。脚本只操作下表对应的聚合仓库，核心库和 CocoaPods 有各自的发布流程。

| 配置目录 | 与 CocoaPods-Xcode 同级的发布仓库 | 唯一产品 | 主 SDK | Adapter |
| --- | --- | --- | --- | --- |
| [Admob](Admob) | iOS-MSSDK-Admob-SPM | MSSDKAdMob | Google Mobile Ads 13.3.0 | 12 |
| [Max](Max) | iOS-MSSDK-Max-SPM | MSSDKMax | AppLovin 13.6.2 | 14 |
| [Ironsource](Ironsource) | iOS-MSSDK-Ironsource-SPM | MSSDKIronSource | LevelPlay 9.4.1 | 13，含 Yandex |

三个入口都固定依赖核心 SPM 标签 `5.0.1`，对应 MSSDK 5.0.1.0 Build 1。给游戏方提供所选聚合仓库的一个地址即可。具体接入步骤见各目录 README。

## 验证基准

[qa-5.0.1.0.json](qa-5.0.1.0.json) 记录各聚合的 Pod 版本、官方 SPM 对应版本、独立 ZIP 的 SHA-256 和每个 Adapter 的真机与模拟器二进制 SHA-256。基准取自 5.0.1.0 的 Podfile 和三套解析记录。AdMob 使用 5.0.1.0 分支的锁文件，MAX 使用本次工作区的锁文件，IronSource 使用提交 `617e610` 中与该 Podfile 逐项相符的 13 个 Adapter 锁定记录。发布脚本直接使用此快照，打包时不读取源码仓库。

- AdMob 和 MAX 的 Google Mobile Ads 均为 13.3.0。IronSource 的 AdMob Adapter 要求 13.5.0，按 [Google 官方说明](https://developers.google.com/admob/ios/rel-notes) 使用 Xcode 26.2 或更高版本。
- 同一份原厂 Adapter ZIP 可能对应不同的 Pod 版本、SPM 标签和文件名，按实际二进制核验。缺少同版 SPM 标签时直接引用原厂 ZIP 和 SHA-256。底层网络 SDK 按版本号核对。Meta 6.21.1 的 SPM 包为静态库，CocoaPods 缓存为动态库。Vungle 7.7.3 和 7.7.4 的 SPM 包为动态库，CocoaPods 缓存为静态库。Adapter 的 SHA-256 校验不代表底层 SDK 文件也逐字节相同。
- MAX 和 IronSource 分别使用 Ads-Global 8.0.0.8 和 8.1.0.8。两份原厂 SDK.zip 都包含两个 XCFramework。PAGAdSDK 独立压缩，保留原厂签名。TikTokBusinessSDK 使用原厂单框架下载地址，其内容与这两个版本附带的框架逐文件相同。
- IronSource 包括 Yandex 8.1.0 及其 AppMetrica 6.3.0 依赖。MAX 的 Bigo 保持 5.1.2。
- 仅 IronSource 的 Bigo 使用独立版本。CocoaPods 基准保留 Adapter 5.9.0.0 和 BigoADS 5.2.1。SPM 固定 [Adapter 5.14.0](https://github.com/ironsource-mobile/LevelPlay-Bigo-Adapter-Swift-Package/blob/5.14.0/Package.swift) 和 [BigoADS 6.3.0](https://github.com/bigo-ads/BigoADS-Swift-Package/blob/6.3.0/README.md)，从框架自动加载资源。基准中的 `pins` 记录 SPM 版本，`spmOverrides` 单独记录该 Adapter 的两份二进制校验值。其它 38 个 Adapter 继续对照 CocoaPods 测试基准。

## 同步与验证

在 CocoaPods-Xcode 根目录运行。同步需要 Python 3 和 SwiftPM。验证需要 Apple Silicon、Xcode、支持 iPhone 16 的 iOS 模拟器以及 Ruby 的 `xcodeproj`。

```sh
python3 SPM/prepare_pangle.py
python3 SPM/release.py sync
for name in Admob Max Ironsource; do
    swift package --package-path "../iOS-MSSDK-$name-SPM" resolve || exit 1
done
python3 SPM/release.py audit
ruby SPM/verify.rb
```

`prepare_pangle.py` 校验原厂包和单框架 ZIP 的 SHA-256，将产物放在各聚合仓库的 `LocalArtifacts/`，该目录不提交到 Git。已有原厂 ZIP 可传 `--archive-dir`，文件名按 `8.0.0.8-SDK.zip` 和 `8.1.0.8-SDK.zip` 命名。仅验证 AdMob 时跳过此步骤。其余命令可以在末尾加 `Admob`、`Max` 或 `Ironsource` 单独处理。

`sync` 同步清单、接入说明、链接文件、资源与许可。检测到冲突时先合并目标仓库内的本地更改。`check` 比对配置和依赖声明。`audit` 还会检查实际解析版本及 Adapter 的两份切片，升级时须以新一轮 QA 确认的版本重建基准。

`verify.rb` 使用临时游戏工程编译 Swift 和 Objective-C 调用。模拟器会核对聚合、每个 Adapter 的类名及 IronSource 的 Bigo 和 Yandex 资源，随后用 `-ObjC` 创建未签名的真机 Release 归档，并检查 IronSource 中 Bigo 的脚本、图片、隐私清单和资源包数量。MSSDK 通过类名发现聚合，`AdapterLinks.c` 为静态库保留类引用，不执行初始化。正式发版前还需验证实际广告加载、展示、关闭、奖励、收入及隐私授权。

## 发布

发布会真正提交、打标签和推送。首次发布 MAX 和 IronSource 前需使用具有目标仓库 Release 写权限的 GitHub CLI 登录，并确认第三方资源的分发许可。示例为首次发布 MAX。

```sh
python3 SPM/release.py publish Max --tag 5.0.1
```

脚本先校验版本及二进制，再原子推送所选聚合仓库的 main 和新标签。MAX 与 IronSource 首次发布 5.0.1 时还会创建 GitHub Release 并上传对应的 PAGAdSDK ZIP。上传成功后，从没有 LocalArtifacts 的干净游戏工程复核下载与接入。只推送 Git 文件会导致远程用户缺少 Pangle。

推送失败时先核对本地提交、标签和远端状态。若 Git 推送成功但 Release 上传失败，保留原标签，在对应仓库中通过 GitHub CLI 将已验证的 ZIP 补到 5.0.1 Release。后续版本可复用相同文件。聚合发版不修改 MSSDK 核心 Build 和原有标签。
