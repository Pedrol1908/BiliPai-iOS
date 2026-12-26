# 上游 BiliPai → BiliPai-iOS 覆盖台账

上游 `jay3-yy/BiliPai` 共 8171 个条目、5477 个 Kotlin 文件、18 个 Gradle 模块、40 个 feature 包。本文件按上游包逐一记录 Swift 适配状态，每轮推进并在 GitHub Actions 上编译 + 模拟器验证。

## 核心模块

| 上游模块 | Swift 对应 | 状态 |
| --- | --- | --- |
| `network-core` | `Core/Transport`（BiliTransport / WBISigner / CredentialVault） | ✅ 已适配（含 wbi / Cookie / buvid） |
| `core-data` | `Core/Models`、`Core/API` | 🔄 逐步补齐 |
| `core-player` | `Core/Playback/DualStreamEngine` | ✅ DASH 双流；🔄 直播/离线/字幕进行中 |
| `danmaku-engine` | `Core/Danmaku`（ProtobufWire / DanmakuLayout） | ✅ 视频弹幕；🔄 直播弹幕进行中 |
| `design-system` / `design-tokens` / `brand-motion` | `Design/Palette` | ✅ 基础；🔄 主题/动效待补 |
| `dolby-ffmpeg-decoder` | AVFoundation 系统解码 | ✅ 系统能力替代（无 FFmpeg） |
| `plugin-sdk` | — | ⏳ iOS 沙盒需另做解释执行 |
| `miuix-navigation` | SwiftUI NavigationStack / TabView | ✅ 替代 |
| `settings-core` | `CredentialVault` 设置持久化 | 🔄 扩展中 |
| `app-tv` / `app-wear` / `baselineprofile` / `ci-lint` / `build-logic` | — | ⏳ 平台专属，按 iOS 对应能力（WidgetKit / CarPlay）替代 |

## 40 个 feature 包

| 上游 feature | iOS Swift 对应 | 状态 |
| --- | --- | --- |
| `home` | `Features/Home/HomeFeedView.swift` | ✅ 推荐/热门/排行/轮播/分页 |
| `video` | `Features/Detail`、`Features/Player` | ✅ 详情/分P/DASH/弹幕/倍速/PiP/AirPlay；🔄 评论/字幕 |
| `search` | `Features/Discover/SearchScreen.swift` | 🔄 视频；扩展 UP主/番剧 |
| `bangumi` | `Features/Bangumi/BangumiScreen.swift` | ✅ 索引列表 |
| `dynamic` | `Features/Dynamic/DynamicScreen.swift` | ✅ 动态卡片 |
| `login` | `Features/Profile/QRLoginSheet.swift` | ✅ 扫码；🔄 Cookie 导入 |
| `personal` / `profile` | `Features/Profile/ProfileScreen.swift` | ✅ 账号/历史/收藏夹/设置 |
| `audio` | `DualStreamEngine`（纯音频模式） | ⏳ 听视频/歌词/队列 |
| `comment` | `Features/Comment/CommentSection.swift` | 🔄 本轮 |
| `live` / `livesite` | `Features/Live/LiveScreen.swift` | 🔄 本轮 |
| `message` | `Features/Message/MessageScreen.swift` | 🔄 本轮 |
| `download` | `Features/Download/*` | 🔄 本轮 |
| `watchlater` | `Features/WatchLater/WatchLaterScreen.swift` | 🔄 本轮 |
| `space` | `Features/Space/SpaceScreen.swift` | 🔄 本轮 |
| `video` (字幕) | `Features/Subtitle/SubtitleParser.swift` | 🔄 本轮 |
| `category` / `partition` / `list` | 直播分区 / 频道 | 🔄 本轮 |
| `cast` | `AirPlayRoutePicker` | ✅ AirPlay |
| `aicu` / `article` / `ugc` | — | ⏳ |
| `anime4k` | — | ⏳ iOS 无对应后处理管线 |
| `appfunctions` / `tile` / `widget` / `wear` | WidgetKit / App Intents | ⏳ |
| `following` / `matchinfo` / `nearby` | — | ⏳ |
| `onboarding` / `agreement` / `privacy` | — | ⏳ |
| `plugin` | — | ⏳ |
| `screenshot` / `share` | — | ⏳ |
| `settings` | `ProfileScreen.settingsSheet` | 🔄 持续扩展 |
| `story` / `web` | — | ⏳ |
