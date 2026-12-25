# BiliPai iOS —— DSH 原生重写版（SwiftUI）

**这不是 APK 转 IPA，也不是 WKWebView 网页壳，更不是套用其他项目。** 这是从零编写的独立 iOS 原生客户端，使用 SwiftUI + AVFoundation + CryptoKit + CoreImage，零第三方依赖，由 GitHub Actions 在 macOS runner 上编译并打包 IPA，供你本地自签安装。

## 为什么必须重写

`jay3-yy/BiliPai` 是纯 Android 工程：51 MB Kotlin / Jetpack Compose、18 个 Gradle 模块、Media3、Room、Miuix `-android`、arm64-v8a `.so`、FCM、Wear/TV、QuickJS 多进程插件；仓库内无 Swift / Xcode / KMP iOS target。APK 的 DEX 与 iOS 的 Mach-O 无法互相转换，非越狱 iOS 也无法运行 ART。因此保留的是 BiliPai 的「产品体验与 B 站协议」，全部代码为 iOS 原生重实现。

## 已实现的原生能力

| 模块 | 实现 | 关键文件 |
| --- | --- | --- |
| 首页 | 推荐 / 热门 / 排行三频道、顶部精选轮播、双列视频卡片、下拉刷新、分页加载 | `Features/Home/HomeFeedView.swift` |
| 视频详情 | 封面播放入口、标题/播放弹幕点赞收藏、UP 主、分 P 切换、展开简介、相关推荐 | `Features/Detail/VideoDetailView.swift` |
| 播放引擎 | DASH 音视频双 AVPlayer 同步（漂移 > 0.3s 自动 seek 对齐）、durl 单流兜底、跳过 iOS 不支持的 AV1、清晰度切换、倍速、AirPlay、画中画 | `Core/Playback/DualStreamEngine.swift`, `Features/Player/VideoPlayerScreen.swift` |
| 弹幕 | 自写 protobuf wire 解析 `seg.so`（varint + 跳过未知字段），轨道贪心调度 + `Canvas` 逐帧绘制，支持滚动/顶部/底部、颜色字号、透明度 | `Core/Danmaku/ProtobufWire.swift`, `Core/Danmaku/DanmakuLayout.swift` |
| 搜索 | wbi 签名（`/x/web-interface/wbi/search/type`）、搜索历史 | `Features/Discover/SearchScreen.swift` |
| 番剧 | PGC 索引列表、封面评分标签 | `Features/Bangumi/BangumiScreen.swift` |
| 动态 | 空间动态、JSON card 解析正文与图片 | `Features/Dynamic/DynamicScreen.swift` |
| 我的 | CoreImage 生成二维码扫码登录、Cookie 持久化、观看历史、收藏夹、画质/弹幕/透明度设置 | `Features/Profile/*` |
| 视觉 | B站粉蓝渐变 + 液态玻璃表面（iOS 26+ `glassEffect`，低版本 `ultraThinMaterial` 回退）、底部毛玻璃 TabBar | `Design/Palette.swift` |
| 网络 | 统一请求层、`wbi` mixin_key 置换表与 `w_rid` 签名、buvid3 指纹、Cookie 回收、宽松 JSON 解码、统一错误码 | `Core/Transport/*` |

## 工程结构

```
BiliPai-iOS/
├─ .github/workflows/build-ipa.yml   # macOS runner 出 IPA（unsigned / ad-hoc）
├─ project.yml                       # XcodeGen 工程描述，iOS 17.0+
├─ ExportOptions.plist               # Ad-Hoc 签名导出配置
└─ BiliPai/
   ├─ App/BiliPaiApp.swift
   ├─ Design/Palette.swift
   ├─ Core/Transport/                # CredentialVault / WBISigner / BiliTransport
   ├─ Core/Models/ContentModels.swift
   ├─ Core/API/BiliAPI.swift
   ├─ Core/Playback/DualStreamEngine.swift
   ├─ Core/Danmaku/                  # ProtobufWire / DanmakuLayout
   └─ Features/                      # Home / Detail / Player / Discover / Bangumi / Dynamic / Profile
```

## 云端构建 IPA

1. 把 `BiliPai-iOS/` 整个目录（含隐藏的 `.github/`）推到你的 GitHub 仓库根目录。
2. Actions → `Build BiliPai iOS IPA` → Run workflow，选 `unsigned`，可填自己的 `bundle_id`（默认 `com.yourname.bilipai`）和 `display_name`。
3. 工作流执行：`xcodegen generate` → `xcodebuild -sdk iphoneos CODE_SIGNING_ALLOWED=NO` → `Payload/BiliPai.app` 打包 zip → 校验 `Info.plist` 与主可执行文件 → 上传 Artifact `BiliPai-unsigned-ipa`。
4. 下载解压得到 `BiliPai-unsigned.ipa`。

想在 CI 里直接出签名包：在仓库 Secrets 里加 `P12_BASE64`、`P12_PASSWORD`、`MOBILEPROVISION_BASE64`、`KEYCHAIN_PASSWORD`，并把 `ExportOptions.plist` 里的 `YOUR_TEAM_ID` / `YOUR_PROFILE_NAME` 换成自己的，然后 `sign_mode` 选 `ad-hoc`。

## 本地自签安装

- **Sideloadly**（Win/macOS）：填 Apple ID → 拖入 IPA → Bundle ID 改成唯一值 → Start，7 天有效。
- **AltStore**：AltServer 同 Wi-Fi 安装 AltStore → 在 AltStore 中「+」选 IPA，自动续签。
- **爱思助手 / esign**：有企业或个人开发者证书时可签 1 年。
- 付费 Apple Developer（$99/年）可建 Development/Ad-Hoc 描述文件，稳定性最好。

## 本地构建（可选）

```bash
brew install xcodegen
cd BiliPai-iOS && xcodegen generate
open BiliPai.xcodeproj
# 或命令行出未签名 IPA：
xcodebuild -project BiliPai.xcodeproj -scheme BiliPai -configuration Release \
  -sdk iphoneos -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY='' build
mkdir -p Payload && cp -R build/Build/Products/Release-iphoneos/BiliPai.app Payload/
zip -qry BiliPai-unsigned.ipa Payload
```

## 已知边界

- 未登录时 web playurl 通常只给 480P/720P；扫码登录后带 Cookie 可拿 1080P，更高码率取决于账号权益，不做任何绕过。
- iOS 不支持 AV1 硬解，取流按 H.264/HEVC 优先，自动跳过 AV1。
- 弹幕支持滚动（mode 1）、顶部（5）、底部（4）；高级弹幕与发送弹幕未实现。
- BiliPai 的 `.bpx.js` / QuickJS 独立进程插件体系依赖 Android 进程模型与 JIT，iOS 需另做解释执行沙盒，本版未移植。
- 桌面小组件、Wear/TV、Android Auto、FCM 推送分别对应 WidgetKit、CarPlay、APNs，属后续可扩展项。
- 接口为 B 站公开 Web/App 接口，字段随服务端调整；解析失败时页面显示错误码而不是崩溃。

## 许可证

BiliPai 原项目为 GPLv3。本 iOS 实现为独立编写代码，遵循同样开源精神；分发时请保留版权声明并提供源代码。