# 上游 BiliPai → BiliPai-iOS 覆盖台账

上游 `jay3-yy/BiliPai` 共 8171 个条目、5477 个 Kotlin 文件、18 个 Gradle 模块、40 个 feature 包。本文件按上游包逐一记录 Swift 适配状态，每轮推进并在 GitHub Actions 上编译 + 模拟器验证。

## 核心模块

| 上游模块 | Swift 对应 | 状态 |
| --- | --- | --- |
| `network-core` | `Core/Transport`（BiliTransport / WBISigner / CredentialVault） | ✅ wbi / Cookie / buvid / GET / POST 表单 / 绝对地址请求 |
| `core-data` | `Core/Models/*`、`Core/API/*`（含 +Extended / +Social / +Bangumi / +Article / +Discovery） | ✅ 首页/视频/评论/直播/私信/稍后再看/空间/字幕/搜索/下载/关注/AI总结/番剧/专栏 |
| `core-player` | `Core/Playback/DualStreamEngine` + `Features/Audio` + `Features/Download` | ✅ DASH 双流、离线播放、听视频、直播 HLS、字幕叠加 |
| `danmaku-engine` | `Core/Danmaku` + `Features/Live/LiveDanmakuSocket` | ✅ 视频弹幕（protobuf/Canvas）+ 直播弹幕（WebSocket/zlib）+ 发送弹幕 + **弹幕字号缩放（70%–150%）与速度（0.5x–2.0x）设置** + **弹幕关键词本地屏蔽（`DanmakuFilterStore`：不区分大小写、持久化、视频弹幕与直播弹幕同时过滤，与 JS 插件过滤叠加）** + **弹幕类型屏蔽与重复合并（`DanmakuFilterPolicy` 对齐上游 DanmakuConfig：滚动/顶部/底部/彩色/特殊弹幕开关，重复弹幕窗口合并默认开启、窗口 5/10/15/30 秒、阈值 2）** + **弹幕布局参数（对齐上游 DanmakuConfig 默认值：显示区域比例默认 50%（12.5%–100%）、行高默认 1.2（1.0–1.8）、顶部/底部弹幕停留默认 4 秒（2–10 秒）；轨道数按画布真实高度×区域比例计算，Canvas 按行高绘制）** + **海量弹幕模式（轨道间距缩短至 1/1.35、固定弹幕轨道上限 6 条）与顶部/底部弹幕转滚动（staticDanmakuToScroll，按滚动弹幕入轨与绘制）** |
| `design-system` / `design-tokens` / `brand-motion` | `Design/Palette` + `AppearanceSettings` + `AppIcon` | ✅ 粉蓝渐变、液态玻璃（iOS 26 `glassEffect`）、护眼、主题开关、程序生成的 1024 App 图标 |
| `dolby-ffmpeg-decoder` | AVFoundation 系统解码 | ✅ 系统能力替代（无 FFmpeg） |
| `plugin-sdk` | `Features/Plugin/JSPluginRuntime` + `RuleFilter` + `Features/Intents` | ✅ 适配：JavaScriptCore 进程内解释执行 JS 插件（iOS 无 JIT/多进程 QuickJS，按 iOS 沙盒模型替代）+ JSON/.bp 规则 + App Intents 快捷指令 |
| `miuix-navigation` | SwiftUI NavigationStack / TabView | ✅ 替代 |
| `settings-core` | `CredentialVault` + `AppearanceSettings` | ✅ 登录 / Cookie 导入 / 画质 / 弹幕 / 外观 / 规则 / 缓存 |
| `app-tv` / `app-wear` / `baselineprofile` / `ci-lint` / `build-logic` | `BiliPaiWidget`（WidgetKit appex）+ `Features/Intents` | N/A 平台专属：Android TV / Wear 在 iOS 无对应平台，已用 WidgetKit 小组件与 App Intents 提供等效入口；CarPlay 需 Apple 审批的 entitlement，自签不可用；`baselineprofile/ci-lint/build-logic` 为 Android 构建期工具，iOS 由 XcodeGen + GitHub Actions 流水线替代 |

## 40 个 feature 包

| 上游 feature | iOS Swift 对应 | 状态 |
| --- | --- | --- |
| `home` | `Features/Home/HomeFeedView.swift` | ✅ 推荐/热门/排行/轮播/分页/规则过滤/「换一换」新一批推荐 |
| `video` | `Features/Detail`、`Features/Player`、`VideoActionsBar` | ✅ 详情/分P/DASH/弹幕/倍速/PiP/AirPlay/点赞/投币/收藏/分享/发弹幕/字幕/截图/播放进度记忆与自动续播/**在线观看人数**/**观看进度上报 B 站历史（`x/v2/history/report`）**/**视频笔记（`x/note/publish/list/archive`，详情页笔记区 + 打开完整笔记）**/**视频截取（`Features/Video/ClipStudio.swift`：下载当前 DASH 音视频轨 → AVMutableComposition 拼接起点/时长 → AVAssetExportSession 导出 mp4 → 系统分享）**/**分P切换与自动连播下一P（`VideoPlayerScreen` 拆为外层分P调度 + `PlayerContent`，播完自动切换并重建播放器，顶栏提供下一P按钮）**/**双击画面左右半区快退/快进 10 秒（`SpatialTapGesture` 双击 + 单击互斥手势，居中显示「快退/快进 10 秒」提示，进度钳制在 0 与总时长之间）**/**AB 循环（对齐上游 `VideoAbLoopPolicy`：设置 A/B 点、间隔至少 0.5 秒，播放到 B 点自动回到 A 点，播完自动重播，菜单可清除）**/**上下拖动调节亮度/音量（左半区调屏幕亮度、右半区调播放器音量，HUD 显示百分比，适配上游垂直滑动手势）**/**视频章节/看点（`ViewPoint` / `player/v2` 的 `view_points`：播放器控制栏显示当前章节标题，章节菜单可点击跳转到任意章节起点）**/**视频背景音乐（对齐上游 ViewGrpcRepository：`bgm/multiple/music` 拉取 BGM 列表并在详情页横滑展示；`bgm/detail` wbi 获取专辑/来源/发行时间/榜单/歌手/想听状态；`bgm/recommend_list` 获取使用该音乐的视频；`bgm/wish/update` 想听/取消）** |
| `search` | `Features/Discover/SearchScreen.swift` + `HotSearchList.swift` | ✅ 视频 / UP主 / 番剧 / 专栏 / **直播五分类** + 搜索历史 + bilibili 热搜榜 + **输入联想词（`s.search.bilibili.com/main/suggest`）** + **视频/UP主/番剧/专栏全部分类分页加载更多** + **搜索筛选（对齐上游 SearchRepository Web 参数与 SearchGrpcApi 筛选枚举：视频排序 7 种 / 时长 5 档 / 发布时间 5 档，UP主排序 3 种 + 升降序 + 用户类型 4 种，专栏排序 7 种 + 分区 8 种；筛选变更自动重新搜索，翻页携带当前筛选；`search_type` 对齐为 `bili_user` 并补 `page_size/platform/web_location`）** + **直播搜索（`search_type=live_room`，人气直播/最新开播排序，直播间卡片含封面/主播/在线人数/分区，点击复用 `LiveRoomScreen` 播放；`LiveSearchRoom` 按 `LiveRoomSearchItem` 字段解析）** |
| `bangumi` | `BangumiScreen.swift` + `BangumiDetailScreen.swift` | ✅ 索引列表、新番时间表（按星期切换/更新集数）、番剧详情、评分/简介、选集、追番 |
| `dynamic` | `Features/Dynamic/DynamicScreen.swift` + `FollowingFeedView` | ✅ 推荐动态卡片（解析 `desc.user_profile` 作者与时间）+ 关注流双模式 + **动态点赞（JSON body `x/dynamic/feed/dyn/thumb`）** + **动态评论（`DynamicCommentsSheet`：`/x/v2/reply?type=17&oid=<dyn_id>`，评论/回复/点赞/发表全复用 CommentSection，对应上游 DynamicCommentPreviewApi）** + **转发动态（`RepostSheet`：`x/dynamic/feed/create/dyn`，Web `dyn_req` JSON 协议 scene=4 + `web_repost_src.dyn_id_str`，可附转发语）** + **管理自己的动态（「更多」菜单：置顶/取消置顶 `x/dynamic/feed/space/set_top|rm_top`，设为仅自己可见/公开 `x/dynamic/feed/dyn/private_pub_setting` 的 object_id JSON + private_pub/public_pub，删除动态 `x/dynamic/feed/operate/remove`）** + **删除自己的动态（对齐上游 DynamicDeletePolicy：仅本人动态显示删除按钮，确认弹窗提示不可恢复，`x/dynamic/feed/operate/remove` JSON body `dyn_id_str` + 可选 `dyn_type`/`rid_str`，成功后重新加载动态流）** + **分享到私信（`DynamicShareToMessageSheet`：复用 Swift gRPC 客户端调用 `bilibili.im.interface.v1.ImInterface/ShareList` 获取最近联系人、`ImInterface/SendMsg` 发送动态分享卡片，按上游 `buildDynamicShareSendRequest`/`buildDynamicShareCardContent` 构造 protobuf 与 JSON 卡片，支持多选联系人与发送结果统计）** + **互动列表（`DynamicReactionSheet`：复用 Swift gRPC 客户端调用 `bilibili.app.dynamic.v2.Dynamic/ReactionList`，按上游 Extend.dyn_type 位值映射动态类型与 basic.rid_str，游标分页加载点赞/转发用户，点击进入其个人空间；错误码 -101/-352/-403 中文提示；`DynamicEntry` 补充 `basic` 字段）** |
| `login` | `QRLoginSheet.swift`、`CredentialImportSheet.swift` | ✅ 扫码登录 + Cookie 导入 |
| `personal` / `profile` | `Features/Profile/ProfileScreen.swift` + `ProfileModel.swift` | ✅ 账号/历史（解析 `history.oid/business/cover/author_name`，**单条删除 `x/v2/history/delete` 与清空 `x/v2/history/clear`、历史关键词搜索 `x/web-interface/history/search`**）/收藏夹/设置/快捷入口 |
| `audio` | `Features/Audio/ListenVideoModel.swift`、`ListenVideoMode.swift`、`LyricsParser.swift` | ✅ 黑胶/封面、队列、定时关闭、LRC 歌词、锁屏媒体控制、**在线歌词（CC 字幕轨转歌词）**、**音乐区排行榜队列** |
| `comment` | `Features/Comment/CommentSection.swift` + `Core/API/BiliAPI+CommentTranslate.swift` | ✅ 最热/最新、评论/回复、**楼中楼分页加载（查看全部回复）**、点赞、发表评论、JS 评论净化、**评论翻译（gRPC `Reply/TranslateReply`：手写 protobuf 请求 type/oid/packed rpid，解析 map 响应字段 17 translatedContent 并反转义 HTML 实体；「翻译/原文」切换）** |
| `live` / `livesite` | `Features/Live/LiveScreen.swift` + `LiveDanmakuSocket.swift` | ✅ 分区（**`room/v1/Area/getList` 动态获取父分区与子分区，父/子分区横滑筛选，接口失败回退内置分区**）、**人气/最新开播排序**、**直播列表滚动分页加载**、**直播间互动投票（`votePanel` + `voteHistory` 原始 JSON 解析：当前投票/历史投票、选项进度条与百分比、剩余时间/结束时间/结果文案；`LiveVoteSheet`）**、**直播间点赞（`likeReportV3` WBI 签名表单：click_time/room_id/uid/anchor_id/web_location/csrf；`BiliTransport.postForm` 新增 wbi 参数）与进房上报（`roomEntryAction` 写入直播观看历史）**、**直播间高能榜（`queryContributionRank` wbi 签名：在线榜/日榜/周榜/月榜切换，展示排名/头像/昵称/粉丝勋章/贡献值；`BiliTransport.requestAbsolute` 新增 wbi 参数支持绝对地址签名请求）**、**关注的直播（`xlive/web-ucenter/user/following`：`FollowedLiveRoom` 解析封面回退链、人气文本「万/亿」解析、转为 LiveRoom；「关注」筛选开关，未登录提示，分页加载）**、直播间、HLS 播放、WebSocket 弹幕（支持 JS 直播弹幕过滤）；修复 `LiveRoom` / `LiveRoomInfo` 字段为驼峰命名以正确解码 `user_cover`、`live_status`、`area_name` 等 snake_case 响应字段（直播间封面与分区名此前会丢失） |
| `message` | `Features/Message/MessageScreen.swift` + `MessageCenterSheet.swift` + `BiliAPI+MessageFeed.swift` | ✅ 私信会话、聊天记录、发送消息（含 csrf / timestamp）；**消息中心（回复我的 `msgfeed/reply`、@我的 `msgfeed/at`、收到的赞 `msgfeed/like`、系统通知 `sys-msg/query_notify_list`，游标分页加载更多，未读数 `msgfeed/unread`，删除条目 `msgfeed/del`，赞提醒开关 `msgfeed/notice`，从「消息」页右上角铃铛进入）** |
| `download` | `Features/Download/DownloadManager.swift` + `ResumableFileDownloader.swift` + `DownloadScreen.swift` | ✅ DASH 双流离线下载、**串行下载队列、暂停/恢复/重试、断点续传（URLSessionDownloadDelegate + resumeData 落盘）、批量缓存（收藏夹工具栏「批量缓存」最多 20 个）**、实时进度、本地播放、删除 |
| `watchlater` | `Features/WatchLater/WatchLaterScreen.swift` | ✅ 列表、添加、移除 |
| `list`（收藏夹内容） | `Features/Space/FavFolderScreen.swift` + `BiliAPI+Favorite.swift` | ✅ 收藏夹分页视频列表，点击进入播放详情 |
| `space` | `Features/Space/SpaceScreen.swift` + `FollowListView.swift` + `Core/Transport/BiliGrpcClient.swift` + `BiliAPI+Opus.swift` | ✅ 资料卡、wbi 投稿列表（`list.vlist` 解码）、UP 主公开动态、关注/粉丝与关注操作、**空间音频（`audio/music-service/web/song/upper`：`SpaceAudioItem` 标题/封面/作者/播放量/时长，点击进入视频详情）**、**空间合集与系列（`seasons_series_list` 合集/系列列表、`seasons_archives_list` 合集内视频、`x/series/archives` 系列内视频，`SpaceCollectionsView` + `SpaceArchivesScreen` 点击进入视频详情）**、**空间图文（上游 gRPC `SpaceOpusApi`：手写 protobuf 请求 `OpusSpaceFlow` → 解析图文卡片/封面/统计/合集/翻页游标，支持全部/图文/视频筛选、合集横滑、瀑布流分页、点开内置 WebScreen 查看 opus）**；新增通用 Swift gRPC 客户端（HTTP/2 帧、x-bili-metadata-bin/device-bin/fawkes/network/locale 头、buvid/登录 Cookie、gzip 解帧） |
| `video` (字幕) | `Features/Subtitle/SubtitleParser.swift` + 播放器叠加 | ✅ 在线字幕轨、SRT/VTT 本地导入、时间轴渲染 |
| `category` / `partition` / `list` | `Features/Category/CategoryScreen.swift` | ✅ 17 个分区频道浏览；首页频道 / 搜索分类 / 直播分区 |
| `following` | `Features/Following/FollowingFeedView.swift` | ✅ 关注 UP 主动态流 + 关注/粉丝管理 |
| `cast` | `AirPlayRoutePicker` | ✅ AirPlay |
| `aicu` | `Features/Aicu/AISummarySheet.swift` | ✅ AI 视频总结（服务端 summary + 分段大纲时间戳） |
| `article` | `Features/Article/ArticleScreen.swift` + `HTMLText` + `ArticleCollection` | ✅ 专栏阅读、HTML 转纯文本、合集导航（上一篇/下一篇，viewinfo data.list）、搜索专栏分类、**点赞（`x/article/like` type 1/3）与收藏（`x/article/favorites/add|del`）** |
| `screenshot` | `Features/Screenshot/ScreenshotSaver.swift` | ✅ ImageRenderer 截图卡片 + 水印 + 保存相册 |
| `web` | `Features/Web/WebScreen.swift` | ✅ WKWebView 内嵌浏览器（前进/后退/刷新/进度） |
| `appfunctions` / `tile` / `widget` / `wear` | `Features/Intents` + `BiliPaiWidget`（WidgetKit appex） | ✅ App Intents 快捷指令 + 主屏小组件；tile/wear iOS 无对应，由小组件/控制中心替代 |
| `onboarding` / `agreement` / `privacy` | `Features/Onboarding/AboutView.swift` | ✅ 关于与隐私说明页 + 同意开关 |
| `settings` | `ProfileScreen.settingsSheet` + `AppearanceSettingsSheet` + `CommentBlockSettingsView` + `CommentBlockRules` | ✅ 画质/**自动最高画质（qn=127 请求服务端允许的最高清晰度，手动切画质后本次会话以手动为准；`PlaybackSource` 解析 accept_quality/accept_description）**/弹幕/透明度/**默认倍速（0.75x–2.0x，进播放器自动应用）**/**自动连播下一P开关**/**记住上次倍速（播放器内切倍速时写回默认倍速）**/**长按画面 2 倍速（临时 2x，松开恢复，设置可关闭）**/**进入视频自动播放开关 / 继续播放提示开关 / 详情页相关推荐显示开关 / 后台播放开关（关闭时退到后台自动暂停，开启时由 AVAudioSession playback 继续出声） / 播放时暂停其他应用声音开关（关闭时 AVAudioSession 使用 `.mixWithOthers` 与其他应用音频混播） / **听视频定时关闭渐弱淡出（对齐上游 SleepTimerFadePolicy：默认 12 秒、5/12/20/30 秒预设、感知平方余弦音量曲线，剩余不足时等比缩放，到期静音停止并恢复音量）** / **听视频自动续播（`playback.listen_video_auto_resume`：进入听视频读取 PlaybackProgressStore 断点并 seek，播放中每 5 秒及切集/退出时写回进度，显示续播提示）** / **重新打开后继续播放（`playback.startup_auto_play_enabled`：`LastPlaybackStore` 持久化上次播放的 bvid/cid/aid/标题/进度，退出播放器时保存，首页顶部显示「继续播放」卡片，点击直接恢复播放并可关闭，设置页可开关）**/弹幕字号与速度/外观/规则/缓存清理/搜索历史清理/播放进度清理；**评论本地屏蔽（对齐上游 CommentBlockRules / CommentBlockPreference：总开关、**屏蔽带货评论（对齐 GoodsReplyFilter.isGoodsReply：高能带货链接 / URL is_goods / extra 带货字段）**、作者 UID、昵称关键词、精确昵称、评论关键词、@ 提及模式 4 档（不屏蔽/纯@/两人及以上/任意@，忽略「回复 @xx:」前缀）、纯表情/符号评论、作者等级 LV0–LV6 及以下；规则持久化 UserDefaults，CommentSection 顶层评论与楼中楼加载均过滤，与 JS 插件过滤叠加）**/**弹幕关键词屏蔽（`DanmakuFilterSettingsView`：关键词列表增删、总开关、视频+直播生效）** |
| `share` | `Features/Share/ShareSheet.swift` | ✅ 系统分享面板 |
| `plugin` | `RuleFilter.swift` + `JSPluginRuntime.swift` + `AppearanceSettings.swift` | ✅ JSON/.bp 规则过滤 + JavaScriptCore 解释执行 JS 插件，四个挂载钩子：`shouldHide(item)`（首页/搜索/分区/关注流）、`filterDanmaku(text)` 视频弹幕、`filterLiveDanmaku(text)` 直播弹幕、`filterComment(text)` 评论，支持持久化/删除。完整 BPX 协议依赖 Android QuickJS 多进程模型，iOS 禁止 JIT 与动态可执行代码，已按「适用适配」原则用 JavaScriptCore 四钩子替代 |
| `anime4k` | — | N/A iOS 无 GL 后处理管线，由系统硬解 + 原生播放器替代 |
| `nearby` | — | N/A iOS 用 AirDrop / SharePlay 替代 |
| `story` | `Features/Story/StoryFeedView.swift` + `StoryModels.swift` | ✅ 竖屏全屏分页故事流，接入上游真实接口 `x/v2/feed/index/story`（`display_id/fnval/ps` 等参数，解析 `cover/player_args/stat`），上下滑动切换，点按播放完整视频 |
| `matchinfo` | `Features/Esports/EsportsScreen.swift` + `BiliAPI+Esports.swift` | ✅ 电竞赛事：游戏切换（`match/search/game/list`）、±30 天赛程（`match/search/list` 队伍/比分/状态/时间）、比赛详情（`match/info`）、回放视频跳转、**赛季列表（`match/search/filter?gid=`）与赛季积分榜（`season/series/match/list?sid=`：各阶段系列赛、战队排名/胜负/积分）**、**选手评分查看（`grade/info?cid=&bo=`：双方选手头像/位置/KDA/平均分/评分人数，无数据时给出提示）**、**选手评分提交（`POST x/esports/grade/player`：cid/bo/player_id/score/csrf，0/2/4/6/8/10 分制，支持多局切换 `bo`）与带评论评分（`POST x/v2/reply/add`：oid/type=1/plat=1/message/grade_id/grade_score/csrf，≤1000 字）**，提交成功后本地立即回显个人评分并刷新服务端统计，-101/84088 等错误码有中文提示；入口在「我的」快捷入口「赛事」 |
| `ugc` | — | N/A 上游无独立 feature 源码（仅一个单元测试文件），无需移植 |

## 结论

- 上游 40 个 feature 包全部有 Swift 对应实现或已说明 N/A 原因；18 个 Gradle 模块映射完毕。
- iOS 端共 72 个 Swift 文件、约 7700 行，零第三方依赖；独立 `BiliPaiWidget` WidgetKit 扩展随 IPA 嵌入。
- 最终验证：GitHub Actions `Build BiliPai iOS IPA`（run #51922598194）在 macOS-15 上完成未签名 IPA 打包与 iOS 模拟器安装/启动/截图，产物 19 个条目、1.65 MB。
