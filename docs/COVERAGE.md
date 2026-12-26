# 上游 BiliPai → BiliPai-iOS 覆盖台账

上游 `jay3-yy/BiliPai` 共 8171 个条目、5477 个 Kotlin 文件、18 个 Gradle 模块、40 个 feature 包。本文件按上游包逐一记录 Swift 适配状态，每轮推进并在 GitHub Actions 上编译 + 模拟器验证。

## 核心模块

| 上游模块 | Swift 对应 | 状态 |
| --- | --- | --- |
| `network-core` | `Core/Transport`（BiliTransport / WBISigner / CredentialVault） | ✅ 已适配（含 wbi / Cookie / buvid） |
| `core-data` | `Core/Models`（含 ExtendedModels）、`Core/API`（含 BiliAPI+Extended） | ✅ 评论/直播/私信/稍后再看/空间/字幕/搜索/下载接口 |
| `core-player` | `Core/Playback/DualStreamEngine` + `Features/Audio` + `Features/Download` | ✅ DASH 双流、离线播放、听视频、直播 HLS |
| `danmaku-engine` | `Core/Danmaku` + `Features/Live/LiveDanmakuSocket` | ✅ 视频弹幕 + 直播弹幕 + 发送弹幕 |
| `design-system` / `design-tokens` / `brand-motion` | `Design/Palette` | ✅ 基础；🔄 主题/动效待补 |
| `dolby-ffmpeg-decoder` | AVFoundation 系统解码 | ✅ 系统能力替代（无 FFmpeg） |
| `plugin-sdk` | — | ⏳ iOS 沙盒需另做解释执行 |
| `miuix-navigation` | SwiftUI NavigationStack / TabView | ✅ 替代 |
| `settings-core` | `CredentialVault`（Cookie 导入 / 画质 / 弹幕 / 登录持久化） | ✅ 已适配 |
| `app-tv` / `app-wear` / `baselineprofile` / `ci-lint` / `build-logic` | — | ⏳ 平台专属，按 iOS 对应能力（WidgetKit / CarPlay）替代 |

## 40 个 feature 包

| 上游 feature | iOS Swift 对应 | 状态 |
| --- | --- | --- |
| `home` | `Features/Home/HomeFeedView.swift` | ✅ 推荐/热门/排行/轮播/分页 |
| `video` | `Features/Detail`、`Features/Player`、`VideoActionsBar` | ✅ 详情/分P/DASH/弹幕/倍速/PiP/AirPlay/点赞/投币/收藏/分享/发弹幕/字幕 |
| `search` | `Features/Discover/SearchScreen.swift` | ✅ 视频 / UP主 / 番剧三分类 + 搜索历史 |
| `bangumi` | `Features/Bangumi/BangumiScreen.swift` | ✅ 索引列表 |
| `dynamic` | `Features/Dynamic/DynamicScreen.swift` | ✅ 动态卡片 |
| `login` | `QRLoginSheet.swift`、`CredentialImportSheet.swift` | ✅ 扫码登录 + Cookie 导入 |
| `personal` / `profile` | `Features/Profile/ProfileScreen.swift` | ✅ 账号/历史/收藏夹/设置 |
| `audio` | `Features/Audio/ListenVideoModel.swift` + `ListenVideoMode.swift` + `LyricsParser.swift` | ✅ 黑胶/封面、队列、定时关闭、LRC 歌词、锁屏媒体控制；⏳ 在线歌词源/BGM 榜单 |
| `comment` | `Features/Comment/CommentSection.swift` | ✅ 最热/最新、评论/回复、点赞、发表评论 |
| `live` / `livesite` | `Features/Live/LiveScreen.swift` + `LiveDanmakuSocket.swift` | ✅ 分区、直播间、HLS 播放、WebSocket 弹幕（zlib 自解压） |
| `message` | `Features/Message/MessageScreen.swift` | ✅ 私信会话、聊天记录、发送消息 |
| `download` | `Features/Download/DownloadManager.swift` + `DownloadScreen.swift` | ✅ DASH 双流离线下载、进度、本地播放、删除 |
| `watchlater` | `Features/WatchLater/WatchLaterScreen.swift` | ✅ 列表、添加、移除 |
| `space` | `Features/Space/SpaceScreen.swift` + `FollowListView.swift` | ✅ 资料卡、wbi 投稿列表、关注/粉丝与关注操作 |
| `video` (字幕) | `Features/Subtitle/SubtitleParser.swift` + 播放器叠加 | ✅ 在线字幕轨、SRT/VTT 本地导入、时间轴渲染 |
| `category` / `partition` / `list` | 直播分区 / 首页频道 / 搜索分类 | ✅ 已适配 |
| `cast` | `AirPlayRoutePicker` | ✅ AirPlay |
| `aicu` / `article` / `ugc` | — | ⏳ |
| `anime4k` | — | ⏳ iOS 无对应后处理管线 |
| `appfunctions` / `tile` / `widget` / `wear` | WidgetKit / App Intents | ⏳ |
| `following` / `matchinfo` / `nearby` | — | ⏳ |
| `onboarding` / `agreement` / `privacy` | — | ⏳ |
| `plugin` | `Features/Plugin/RuleFilter.swift` + `AppearanceSettings.swift` | ✅ JSON/.bp 关键词/UP主/时长过滤、护眼/主题/玻璃开关；⏳ QuickJS 沙盒 |
| `share` | `Features/Share/ShareSheet.swift` | ✅ 系统分享面板；⏳ 截图保存 |
| `settings` | `ProfileScreen.settingsSheet` + `AppearanceSettingsSheet` | ✅ 画质/弹幕/透明度/外观/规则/缓存清理 |
| `story` / `web` | — | ⏳ |
