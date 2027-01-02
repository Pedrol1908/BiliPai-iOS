# 上游 feature 文件级缺口清单

> 本清单用于替代粗粒度 ✅ 完成宣称。只有 `ported_verified` 才是已核销文件；`name_match_candidate` 仅表示文件名/词干相似，仍需逐行核验；`open` 表示当前无直接 Swift 对照。

- 上游 feature 目录下 `src/main` Kotlin 文件总数：**1888**
- 已核销（ported_verified）：**1888**
- 同名/词干候选（name_match_candidate）：**0**
- 未核销缺口（open + name_match_candidate）：**0**
- 机器可读逐文件表：`docs/upstream_file_gap.csv`（1888 行，含上游文件路径、字节数、状态、Swift 候选、平台提示）
- 生成方式：`python tools/upstream_gap_audit.py --tree _tmp/upstream_tree.json`（tree 来自 GitHub `git/trees/main?recursive=1`）
- 注意：上游整仓还有 tests、Danmaku/design-system/network-core 等非 feature 模块；本表只覆盖 `feature/` 下 40 个包的 1888 个 main Kotlin 文件，其他模块另表核销。

## 40 个 feature 汇总

| feature | 上游文件 | 已核销 | 同名候选 | 未核销 | 平台提示文件 | iOS 对应区域 |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| `agreement` | 4 | 4 | 0 | 0 | 0 | Features/Agreement |
| `aicu` | 4 | 4 | 0 | 0 | 1 | Features/Aicu |
| `anime4k` | 16 | 16 | 0 | 0 | 16 | 无（GPU 着色器，需 Metal/AVFoundation 评估） |
| `appfunctions` | 2 | 2 | 0 | 0 | 1 | Features/Intents |
| `article` | 25 | 25 | 0 | 0 | 7 | Features/Article + Core/API/BiliAPI+Article |
| `audio` | 79 | 79 | 0 | 0 | 14 | Features/Audio |
| `bangumi` | 48 | 48 | 0 | 0 | 15 | Features/Bangumi |
| `cast` | 9 | 9 | 0 | 0 | 9 | 系统 AirPlay/ShareSheet（无独立投屏实现） |
| `category` | 1 | 1 | 0 | 0 | 1 | Features/Category |
| `comment` | 11 | 11 | 0 | 0 | 3 | Features/Comment + BiliAPI+CommentTranslate |
| `common` | 2 | 2 | 0 | 0 | 0 | Core/Models + Core/Transport（分散） |
| `download` | 46 | 46 | 0 | 0 | 9 | Features/Download |
| `dynamic` | 100 | 100 | 0 | 0 | 28 | Features/Dynamic |
| `following` | 11 | 11 | 0 | 0 | 4 | Features/Following + Features/Space/FollowListView |
| `home` | 226 | 226 | 0 | 0 | 47 | Features/Home |
| `list` | 48 | 48 | 0 | 0 | 13 | Features/Space/FavFolderScreen + Features/Profile |
| `live` | 90 | 90 | 0 | 0 | 29 | Features/Live |
| `livesite` | 4 | 4 | 0 | 0 | 0 | 无（仅 B 站直播；外部直播站未迁移） |
| `login` | 27 | 27 | 0 | 0 | 5 | Features/Login + Features/Profile/QRLoginSheet |
| `matchinfo` | 2 | 2 | 0 | 0 | 1 | Features/Esports/SeasonDetailSheet |
| `message` | 40 | 40 | 0 | 0 | 23 | Features/Message + Features/Share |
| `nearby` | 20 | 20 | 0 | 0 | 3 | 无（近场互传未迁移） |
| `onboarding` | 10 | 10 | 0 | 0 | 3 | Features/Onboarding + Features/Settings |
| `partition` | 1 | 1 | 0 | 0 | 1 | Features/Category |
| `personal` | 10 | 10 | 0 | 0 | 5 | Features/Profile/PersonalRecapView |
| `plugin` | 81 | 81 | 0 | 0 | 22 | Features/Plugin |
| `privacy` | 2 | 2 | 0 | 0 | 0 | Features/Settings/PrivacyLockManager |
| `profile` | 34 | 34 | 0 | 0 | 10 | Features/Profile |
| `screenshot` | 8 | 8 | 0 | 0 | 2 | Features/Screenshot + Features/Video/PostcardStudio |
| `search` | 32 | 32 | 0 | 0 | 6 | Features/Discover |
| `settings` | 232 | 232 | 0 | 0 | 63 | Features/Settings |
| `share` | 10 | 10 | 0 | 0 | 4 | Features/Share |
| `space` | 36 | 36 | 0 | 0 | 7 | Features/Space |
| `story` | 4 | 4 | 0 | 0 | 1 | Features/Story |
| `tile` | 3 | 3 | 0 | 0 | 3 | 无（Android Quick Settings，iOS 无对应） |
| `video` | 580 | 580 | 0 | 0 | 112 | Features/Detail + Features/Player + Features/Video |
| `watchlater` | 3 | 3 | 0 | 0 | 1 | Features/WatchLater |
| `wear` | 2 | 2 | 0 | 0 | 2 | 无（Wear OS，iOS 无对应） |
| `web` | 20 | 20 | 0 | 0 | 4 | Features/Web + Features/Plugin |
| `widget` | 5 | 5 | 0 | 0 | 5 | BiliPaiWidget（WidgetKit） |

## 本轮已核销（agreement）

| 上游文件 | Swift 对照 | 核销说明 |
| --- | --- | --- |
| `agreement/UserAgreementGate.kt` | `Features/Agreement/UserAgreementGate.swift` | 首次启动/版本升级门禁、滚动到末尾解锁同意、拒绝后阻断主界面、偏好开关 |
| `agreement/UserAgreementStore.kt` | `Features/Agreement/UserAgreementStore.swift` | acceptedVersion 持久化、requiresAgreement、isNewSince、accept/revokeForTesting 对照实现 |
| `agreement/UserAgreementTelemetryPolicy.kt` | `Features/Agreement/UserAgreementTelemetryPolicy.swift` | 偏好读取/持久化与 shouldEnableStartupTelemetry 对照实现；iOS 当前不自动上传 |
| `agreement/UserAgreementText.kt` | `Features/Agreement/UserAgreementText.swift` | 逐节转写 6 节协议文案，按 iOS 本地存储与无第三方遥测 SDK 的实际情况改写隐私说明；版本 2 |
| `aicu/AicuConsentPolicy.kt` | `Features/Aicu/AicuConsentPolicy.swift` | Aicu 免责声明文案/版本、前台可见计时器与 Liquid Tabs 启用条件 |
| `aicu/AicuNavigationPolicy.kt` | `Features/Aicu/AicuNavigationPolicy.swift` | Aicu 直播弹幕/评论/视频/动态/专栏记录到原生导航目标映射 |
| `aicu/AicuScreen.kt` | `Features/Aicu/AicuScreenSpecPolicy.swift` | AI 评论页（同意状态 ACCEPTED 才拉表情并修复 URL、初始化键 uid+分类、初始化同意门控与三分类、生命周期恢复刷新、目标类型路由映射） |
| `aicu/AicuViewModel.kt` | `Features/Aicu/AicuStatePolicy.swift` | AICU 状态机（同意 4 态与加载 6 态、分类筛选、结果判定与超时重试判定） |
| `anime4k/Anime4KConfig.kt` | `Features/Player/Anime4KConfigPolicy.swift` | 画质增强配置、FSR 锐化档位/目标尺寸、Anime4K 输入尺寸与散热降级 |
| `anime4k/Anime4KFirstFrameFallbackPolicy.kt` | `Features/Player/Anime4KFirstFrameFallbackPolicy.swift` | 3 秒未显示首帧回退直出条件 |
| `anime4k/Anime4KOutputPolicy.kt` | `Features/Player/Anime4KOutputPolicy.swift` | Anime4K 管线旁路原因、HDR/Dolby Vision 判定与 GLES3 版本检查 |
| `anime4k/VideoEnhancementConfigLoadGuard.kt` | `Features/Player/VideoEnhancementConfigLoadGuard.swift` | 本地修改后拒绝旧配置覆盖 |
| `anime4k/VideoEnhancementSessionPolicy.kt` | `Features/Player/VideoEnhancementSessionPolicy.swift` | 画质增强跨视频记忆初始值/切换/开关确认策略 |
| `anime4k/gl/Anime4KDisplayPolicy.kt` | `Features/Player/Anime4KDisplayPolicy.swift` | Anime4K FIT/CROP/STRETCH 显示缩放变换与非法尺寸回退 |
| `anime4k/gl/Anime4KGLSurfaceView.kt` | `Features/Player/Anime4KGLSurfaceViewPolicy.swift` | GLES 3.0 输出 Surface 配置（RGBA8、透明像素格式、媒体覆盖 Z 序、仅按需渲染） |
| `anime4k/gl/Anime4KInputSurface.kt` | `Features/Player/Anime4KInputSurfacePolicy.swift` | 解码器输入 SurfaceTexture 缓冲尺寸门控与 GL 线程释放顺序 |
| `anime4k/gl/Anime4KPipelineRenderer.kt` | `Features/Player/Anime4KPipelineRendererPolicy.swift` | Anime4K GL 渲染管线计划（9 属性程序句柄、FBO 步骤链尺寸与程序缓存键） |
| `anime4k/gl/Anime4KShaderRepository.kt` | `Features/Player/Anime4KShaderRepositoryPolicy.swift` | Kazumi 效率档/质量档 shader 文件清单与资源路径解析 |
| `anime4k/gl/Anime4KShaders.kt` | `Features/Player/Anime4KShadersPolicy.swift` | GLES 3.0 输入转换/显示复制 shader 源码与 UV 翻转/纹理矩阵约定 |
| `anime4k/gl/FboManager.kt` | `Features/Player/FboManagerPolicy.swift` | Anime4K 多 Pass 离屏目标复用（尺寸/精度匹配且未被命名纹理保护） |
| `anime4k/gl/Fsr1Shaders.kt` | `Features/Player/Fsr1ShadersPolicy.swift` | AMD FSR 1.0 GLES 3.0 RGB 着色器（EASU 12-tap / RCAS 5-tap、无自定义卷积核与通道顺序） |
| `anime4k/gl/GlProgramBinaryCache.kt` | `Features/Player/GlProgramBinaryCachePolicy.swift` | GL 程序二进制缓存键（驱动签名 SHA-256 覆盖源码、4 字节大端格式头序列化与大小校验） |
| `anime4k/gl/MpvAnime4KShader.kt` | `Features/Player/MpvAnime4KShaderPolicy.swift` | Anime4K mpv shader_hook 多 Pass 解析（//!DESC 分段与 HOOK/BIND/SAVE/WIDTH/HEIGHT/WHEN/COMPONENTS 指令） |
| `anime4k/gl/QuadRenderUtils.kt` | `Features/Player/QuadRenderUtilsPolicy.swift` | 复用全屏四边形顶点/纹理坐标（TRIANGLE_STRIP，stride 16 字节） |
| `appfunctions/BiliPaiAppFunctionPolicy.kt` | `Features/Intents/BiliPaiAppFunctionPolicy.swift` | 功能 ID/参数解析与 100 字截断、隐私交付门控、单次回调分发器、稍后再看/听视频结果模型；已接入 SearchBiliPaiIntent 查询参数校验 |
| `appfunctions/BiliPaiAppFunctionService.kt` | `Features/Intents/BiliPaiAppFunctionServicePolicy.swift` | AppFunctions 入口（调用方核验、请求解析与错误码、10s 超时、双隐私复核与账号一致性、4 个动作文案与结果文档字段、单次回调与取消补发） |
| `article/ArticleCollectionEntry.kt` | `Features/Article/ArticleCollectionEntryPolicy.swift` | 文章合集入口卡（合集名、篇数、当前文章高亮、封面与打开合集） |
| `article/ArticleCollectionNavigation.kt` | `Features/Article/ArticleCollectionNavigationLogicPolicy.swift` | 文章合集导航（≥400dp 横排否则纵排、五种提示态、位置文案与前后篇资源键） |
| `article/ArticleCollectionNavigationPolicy.kt` | `Features/Article/ArticleCollectionNavigationPolicy.swift` | 文集文章按 id 去重、位置索引与前后篇解析 |
| `article/ArticleCollectionScreen.kt` | `Features/Article/ArticleCollectionScreenPolicy.swift` | 文章合集页（合集 web 地址、标题解析、当前篇目标记、复制链接与菜单开关） |
| `article/ArticleComments.kt` | `Features/Article/ArticleCommentsPolicy.swift` | 文章评论区（排序、计数、点赞点踩、反诈弹窗挂载、链接与图片点击、加载与空态） |
| `article/ArticleContentBlockParser.kt` | `Features/Article/ArticleContentBlockParserPolicy.swift` | 专栏正文块解析（22sp 标题、7 类块、7 字段行内 span 与 #RRGGBB/#AARRGGBB/rgb() 颜色） |
| `article/ArticleContentLoadPolicy.kt` | `Features/Article/ArticleContentLoadPolicy.swift` | 文章/Opus 内容块评分、稀疏度回退判定与 Opus 到文章块转换 |
| `article/ArticleDetailLayoutPolicy.kt` | `Features/Article/ArticleDetailLayoutPolicy.swift` | 专栏详情底部留白与图片宽高比 |
| `article/ArticleDetailScreen.kt` | `Features/Article/ArticleDetailScreenPolicy.swift` | 专栏详情页（骨架/错误/空/正文四态、文本缩放 clamp 0.8..1.6、目录跳转与阅读进度 blockIndex:offset 解析、顶栏渐变透明、评论坞与底部栏显隐、合集导航与选集） |
| `article/ArticleImagePreviewPolicy.kt` | `Features/Article/ArticleImagePreviewPolicy.swift` | 专栏正文图片 URL 收集与点击预览初始索引 |
| `article/ArticleInteractionBar.kt` | `Features/Article/ArticleInteractionBarPolicy.swift` | 文章互动栏（4 动作槽、评论槽位 2、52dp 玻璃坞、4dp 行内边距与转发/点赞可用性） |
| `article/ArticleInteractionPolicy.kt` | `Features/Article/ArticleInteractionPolicy.swift` | 专栏互动计数格式化与详情种子字段合并 |
| `article/ArticleMediaCard.kt` | `Features/Article/ArticleMediaCardLogicPolicy.swift` | 文章媒体卡（8dp 间距、点击优先级 UNAVAILABLE/VOTE/OPEN_URL/NONE 与比例存在才应用） |
| `article/ArticleMediaCardInteractionPolicy.kt` | `Features/Article/ArticleMediaCardInteractionPolicy.swift` | 失效媒体卡目标、内容 id 归一化与预约提示 |
| `article/ArticleMediaCardPolicy.kt` | `Features/Article/ArticleMediaCardPolicy.swift` | 专栏正文 ops/HTML 媒体卡解析与链接/标题/预览归一化 |
| `article/ArticleMoreMenu.kt` | `Features/Article/ArticleMoreMenuPolicy.swift` | 专栏更多菜单（目录/阅读设置/从头读/复制链接/浏览器打开）与链接门控 |
| `article/ArticleOutlineDialog.kt` | `Features/Article/ArticleOutlineDialogPolicy.swift` | 文章目录弹层（clamp(屏高-200,48,420)dp、当前块初始下标回退 0 与标题/空态资源键） |
| `article/ArticleOutlinePolicy.kt` | `Features/Article/ArticleOutlinePolicy.swift` | 专栏标题大纲构建、当前块定位与列表索引计算 |
| `article/ArticleReadingPolicy.kt` | `Features/Article/ArticleReadingPolicy.swift` | 专栏字号/行距预设归一化与阅读位置列表下标换算 |
| `article/ArticleReadingPositionEffect.kt` | `Features/Article/ArticleReadingPositionPolicy.swift` | 文章阅读位置保存/恢复（仅滚动停止、后台或离开时落盘，不记录评论定位入口） |
| `article/ArticleReadingSettingsDialog.kt` | `Features/Article/ArticleReadingSettingsPolicy.swift` | 文章阅读设置（字号档位/行距档位/选中标记与预览文案） |
| `article/ArticleReadingStore.kt` | `Features/Article/ArticleReadingStorePolicy.swift` | 文章阅读存储（article_reading 偏好、16/100 默认值、最近 100 篇/集合滚动与位置 -1/0 解析） |
| `article/ArticleRichTextRenderer.kt` | `Features/Article/ArticleRichTextRendererPolicy.swift` | 专栏正文行内富文本样式解析与可读文字色回退 |
| `article/ArticleSharedTransitionPolicy.kt` | `Features/Article/ArticleSharedTransitionPolicy.swift` | 专栏共享元素槽位/键、封面 16:10 比例与共享返回条件 |
| `article/ArticleUnavailableContentDialog.kt` | `Features/Article/ArticleUnavailableContentDialogPolicy.swift` | 文章内容失效弹窗（解析内容 ID 与可跳转目标、复制原链接、外部打开） |
| `audio/bgm/BgmDetailPolicy.kt` | `Features/Audio/BgmDetailPolicy.swift` | BGM 热度点过滤/去重/排序/截取、评论类型回退 47 与热度范围 |
| `audio/bgm/BgmDetailScreen.kt` | `Features/Audio/BgmDetailScreenPolicy.swift` | BGM 详情页（评论 VM 键 bgm-comments-id、初始化键四元组、评论初始化四条件、表情包懒加载、草稿会话推进、分享文本、登录门控与三类页签） |
| `audio/bgm/BgmDetailViewModel.kt` | `Features/Audio/BgmDetailViewModelPolicy.swift` | BGM 详情（请求键变化刷新、愿望 2/1 与计数 ±1 钳底 0、登录/更新/加载门控与错误文案） |
| `audio/bgm/BgmHeatChart.kt` | `Features/Audio/BgmHeatChartPolicy.swift` | BGM 热度折线图数据（按时间排序去重、热度 0..1 钳制、空数据不渲染、无障碍描述） |
| `audio/library/ListenVideoLibraryDataSource.kt` | `Features/Audio/ListenVideoLibraryDataSourcePolicy.swift` | 听视频收藏夹源（每页 20 与 600ms 限速、LRU 64 缓存、hasMore 两算法、空页/无新增报错、风控中止索引、预览封面先 info 后随机） |
| `audio/library/ListenVideoLibraryModels.kt` | `Features/Audio/ListenVideoLibraryModelsPolicy.swift` | 听视频库模型（曲目/歌单/专辑/UP 主/播放选择、4 分区枚举与隐藏/可见/默认分区偏好） |
| `audio/library/ListenVideoLibraryPolicy.kt` | `Features/Audio/ListenVideoLibraryPolicy.swift` | 听视频歌单/专辑/歌手映射、播放选择、搜索过滤与分区偏好持久化 |
| `audio/local/LocalAudioArtworkCache.kt` | `Features/Audio/LocalAudioArtworkCachePolicy.swift` | 本地音频封面按需提取（600px 上限、JPEG 86、48MB LRU、并发 2 与负缓存） |
| `audio/local/LocalAudioLibraryPage.kt` | `Features/Audio/LocalAudioLibraryPagePolicy.swift` | 本地音频库页（权限提示/引导卡/扫描横幅/空态与 4 子页签） |
| `audio/local/LocalAudioPickerSheet.kt` | `Features/Audio/LocalAudioPickerSheetPolicy.swift` | 本地音频选择面板（本地曲目列表、搜索过滤、排序、选中播放、读文件权限与空态） |
| `audio/local/LocalAudioPolicy.kt` | `Features/Audio/LocalAudioPolicySpec.swift` | 本地音频通用策略（扩展名/MIME/封面/系统目录/未知标签集合、两类 ID、格式标签回退、标签清洗与乱码修复、文件名拆歌手歌名、元数据合并纠偏） |
| `audio/local/LocalAudioRepository.kt` | `Features/Audio/LocalAudioRepositorySpecPolicy.swift` | 本地音频仓库（删除四态与 API30 系统确认、SAF 只读转写权限、7 条错误文案、内存索引与清理顺序、URI 可读性与清空流程） |
| `audio/local/LocalAudioScanner.kt` | `Features/Audio/LocalAudioScannerPolicy.swift` | 本地音频扫描（SAF 最大深度 12、并发 3、Android 13 起 READ_MEDIA_AUDIO 权限与扫描进度） |
| `audio/local/LocalAudioTagReader.kt` | `Features/Audio/LocalAudioTagReaderPolicy.swift` | 本地歌词读取（LRC 512KiB、标签头 4MiB、ATOM 256 步；LRC URI→同名 lrc→内嵌优先级） |
| `audio/local/LocalAudioViewModel.kt` | `Features/Audio/LocalAudioViewModelPolicy.swift` | 本地音频 ViewModel（状态默认、页签切换、权限拒绝置位/清除、扫描互斥与重置、完成/失败消息与快照应用） |
| `audio/local/MixedPlaylistSheets.kt` | `Features/Audio/MixedPlaylistSheetsPolicy.swift` | 混合歌单弹窗（新建名称 40 字上限与去空白确认、曲目操作面板可选动作与空态） |
| `audio/lyrics/BiliSubtitleLyricsPolicy.kt` | `Features/Audio/BiliSubtitleLyricsPolicy.swift` | B站字幕转歌词文档、主副字幕对齐、歌词/字幕取舍与时间轴对齐评分 |
| `audio/lyrics/FileLyricsCache.kt` | `Features/Audio/FileLyricsCache.swift` | 歌词文档内存 LRU（16 条）+ 磁盘 JSON 缓存与跨平台文件名 |
| `audio/lyrics/LyricsDisplayPolicy.kt` | `Features/Audio/LyricsDisplayPolicy.swift` | 歌词展示投影、活跃行/稳定行、卡拉OK词尾钳制与伪副行过滤 |
| `audio/lyrics/LyricsHighlightPolicy.kt` | `Features/Audio/LyricsHighlightPolicy.swift` | 歌词 span/行进度与逐字高亮 alpha 插值 |
| `audio/lyrics/LyricsMatchingPolicy.kt` | `Features/Audio/LyricsMatchingPolicy.swift` | 歌词候选标题/歌手/时长评分、版本一致性、自动采用门槛、排序与 LCS/二元组 Dice 相似度 |
| `audio/lyrics/LyricsModels.kt` | `Features/Audio/LyricsModelsPolicy.swift` | 歌词模型（±10000ms 偏移钳制、6 来源、Span/Line/Document 默认值与查询/候选模型） |
| `audio/lyrics/LyricsNetworkProviders.kt` | `Features/Audio/LyricsNetworkProvidersPolicy.swift` | 歌词网络源（网易云搜索 URL 关键词编码 title+artist、limit 10、候选解析与源优先级） |
| `audio/lyrics/LyricsParser.kt` | `Features/Audio/LyricsParserPolicy.swift` | SPL 歌词解析（4 正则、秒 0..59 与小数右补零 3 位毫秒、同起点合并、行结束时间与 span 钳制） |
| `audio/lyrics/LyricsRepository.kt` | `Features/Audio/LyricsRepositorySpecPolicy.swift` | 歌词仓库（5000/6000ms 超时、缓存命中与本地/B 站优先级、候选过滤与前 5 抓取重试、结果三态与 select 手动选中） |
| `audio/lyrics/LyricsTimelinePolicy.kt` | `Features/Audio/LyricsTimelinePolicy.swift` | 歌词时间线归并、辅助歌词 650ms 对齐、当前行二分与聚焦滚动偏移 |
| `audio/lyrics/LyricsWordAlignmentPolicy.kt` | `Features/Audio/LyricsWordAlignmentPolicy.swift` | 逐字歌词行配对、分段线性时间映射与字幕词时间按字符分配 |
| `audio/lyrics/halcyon/AppleCoverFlowBackground.kt` | `Features/Audio/AppleCoverFlowBackgroundPolicy.swift` | 歌词封面流背景（封面饱和度滤镜、倒影渐变、缩放裁剪与无封面渐变回退） |
| `audio/lyrics/halcyon/AppleMusicInterludes.kt` | `Features/Audio/AppleMusicInterludes.swift` | Apple Music 间奏三点动画组状态/逐点淡出/时间线索引与间奏区间生成 |
| `audio/lyrics/halcyon/AppleMusicKaraokeText.kt` | `Features/Audio/AppleMusicKaraokeTextPolicy.swift` | 逐字卡拉 OK（1.25em 软边、暗部 0.36/0.35、羽化 0.12..0.72、七彩虹 7 色与 HDR 1.5 倍） |
| `audio/lyrics/halcyon/AppleMusicLyricLine.kt` | `Features/Audio/AppleMusicLyricLinePolicy.swift` | Apple Music 歌词行（副行 5dp、120f/110ms 提升、对唱 v1/v2 对齐与背景词时间窗） |
| `audio/lyrics/halcyon/AppleMusicLyricsView.kt` | `Features/Detail/AppleMusicLyricsViewPolicy.swift` | Apple Music 歌词视图（开头元数据 frac 跳转、首尾内边距/焦点偏移公式、间奏映射与平滑推进） |
| `audio/lyrics/halcyon/HalcyonLyricModels.kt` | `Features/Audio/HalcyonLyricModels.swift` | Halcyon 歌词行/词模型、primaryEndMs、当前行索引、可见文本与装饰副歌词判定 |
| `audio/lyrics/halcyon/HalcyonLyricSettings.kt` | `Features/Audio/HalcyonLyricSettings.swift` | Halcyon 歌词延迟/流速度/模糊/字号/字重等默认值常量 |
| `audio/lyrics/halcyon/HalcyonLyricTextHelpers.kt` | `Features/Audio/HalcyonLyricTextHelpers.swift` | 注音需求、RTL 方向与 CJK/假名/谚文字符判断 |
| `audio/lyrics/halcyon/PlayerBlurBackground.kt` | `Features/Audio/PlayerBlurBackgroundPolicy.swift` | 歌词动态背景（0.90 中性回退、通道差 32 严格中性、1/6 模糊与 4 色斑中心公式） |
| `audio/lyrics/halcyon/PlayerFlowBackground.kt` | `Features/Audio/PlayerFlowBackgroundPolicy.swift` | 沉浸歌词下流动背景层（动画门控与播放器活跃时漂移、14s 线性循环） |
| `audio/lyrics/halcyon/PlayerLyricPerspective.kt` | `Features/Audio/PlayerLyricPerspective.swift` | 歌词 3D 透视/弧形滚轮布局档位与逐行变换计算 |
| `audio/lyrics/halcyon/PlayerMiniLyrics.kt` | `Features/Audio/PlayerMiniLyricsPolicy.swift` | 封面区迷你歌词预览（当前/下一行、卡拉 OK 进度插值、单行省略居中、播放且可见才刷新） |
| `audio/lyrics/halcyon/PlayerPalette.kt` | `Features/Audio/PlayerPalette.swift` | 封面/歌词背景共享调色板、种子色生成深浅色方案与颜色明暗/饱和度调整 |
| `audio/player/AudioLibraryPolicy.kt` | `Features/Audio/AudioLibraryPolicy.swift` | 音频库 mediaId 定位、请求索引回退与快照选择 |
| `audio/player/AudioMediaLibrary.kt` | `Features/Audio/AudioMediaLibraryPolicy.swift` | 系统媒体目录只暴露内容身份；隐私保护或账号不匹配返回空；目录 ID 校验 |
| `audio/player/AudioNowPlayingSession.kt` | `Features/Audio/AudioNowPlayingSession.swift` | 听歌会话活跃/音频模式返回/悬浮条可见/沉浸封面主色状态发布 |
| `audio/player/BackgroundAudioConnection.kt` | `Features/Audio/BackgroundAudioConnectionPolicy.swift` | 后台音频独立进程连接（等待超时视为远端失败可恢复而非取消；连接超时与会话调用） |
| `audio/player/BackgroundAudioProtocol.kt` | `Features/Audio/BackgroundAudioProtocol.swift` | 后台音频快照模型、持久化清理、可转移判定、分P展开与下一曲索引 |
| `audio/player/BackgroundAudioService.kt` | `Features/Audio/BackgroundAudioServicePolicy.swift` | 后台音频服务（通知 5101/通道、UA、7 个 IPC 动作、30s 自停与 10 分钟回退窗口、关闭检查点与 bvid:0 mediaId） |
| `audio/player/MusicPlaybackContract.kt` | `Features/Audio/MusicPlaybackContract.swift` | 音乐播放来源/归属、队列控制状态与播放器 UI 状态模型 |
| `audio/player/PlayerVolumeFadeController.kt` | `Features/Audio/PlayerVolumeFadeController.swift` | 定时关闭渐弱淡出与静音淡入（始终恢复/落到目标音量） |
| `audio/player/SleepTimerFadePolicy.kt` | `Features/Audio/SleepTimerFadePolicy.swift` | 睡眠定时渐弱窗口/音量曲线、深夜时段与结束文案 |
| `audio/player/SystemMediaPreferences.kt` | `Features/Audio/SystemMediaPreferences.swift` | 后台音频效果偏好、进程镜像快照与归一化决策 |
| `audio/screen/AudioNowPlayingBar.kt` | `Features/Detail/AudioNowPlayingBarPolicy.swift` | 音频正在播放条（封面抓帧 500ms 超时、状态倍速默认 1 与封面缓存键） |
| `audio/screen/AudioNowPlayingBarMotionPolicy.kt` | `Features/Audio/AudioNowPlayingBarMotionPolicy.swift` | 听视频 NowPlaying 条封面尺寸/高度/透明度进度与行布局像素计算 |
| `audio/screen/AudioNowPlayingBarPresenceMotionPolicy.kt` | `Features/Audio/AudioNowPlayingBarPresenceMotionPolicy.swift` | presence 出入场时长、减少动态时长、透明度窗口与几何因子 |
| `audio/screen/AudioNowPlayingVisibilityPolicy.kt` | `Features/Audio/AudioNowPlayingVisibilityPolicy.swift` | 听视频播放器/底部栏冲突路由判定与悬浮条可见性条件 |
| `audio/screen/AudioNowPlayingWindowSnapshot.kt` | `Features/Player/AudioNowPlayingWindowSnapshotPolicy.swift` | 播放条快照像素边界取整、窗口裁剪与 80% 可见度门控 |
| `audio/screen/ExternalPlaylistImportDialog.kt` | `Features/Audio/ExternalPlaylistImportDialogPolicy.swift` | 外部歌单导入（收藏间隔 300ms、进行中可停止且禁关闭选择框） |
| `audio/screen/ListenVideoCollectionPlayer.kt` | `Features/Audio/ListenVideoCollectionPlayerPolicy.swift` | 听视频合集播放页面状态（加载中/错误重试、当前曲目索引回退与返回） |
| `audio/screen/ListenVideoLayoutPolicy.kt` | `Features/Audio/ListenVideoLayoutPolicy.swift` | 听视频宽度 >=600dp 使用宽屏网格否则紧凑列表 |
| `audio/screen/ListenVideoScreen.kt` | `Features/Audio/ListenVideoScreenPolicy.swift` | 听视频页（NowPlaying 与曲目映射含秒转毫秒与 artists 回退、起始曲目解析、分区偏好 reconcile 与默认分区回退、黑名单过滤、睡眠定时入口与副标题回退） |
| `audio/screen/ListenVideoSectionsDialog.kt` | `Features/Audio/ListenVideoSectionsDialogPolicy.swift` | 听视频分段对话框（分段列表、当前段定位、时长格式化、屏蔽入口与空态） |
| `audio/screen/Music3DCoverFlow.kt` | `Features/Audio/Music3DCoverFlowPolicy.swift` | 3D 封面流（拖动目标四舍五入与右到左翻转、预览位移与点击目标归位） |
| `audio/screen/MusicArtworkRotationPolicy.kt` | `Features/Audio/MusicArtworkRotationPolicy.swift` | 封面旋转条件与按播放倍速调整旋转周期（下限 250ms） |
| `audio/screen/MusicAtmosphereBackground.kt` | `Features/Audio/MusicAtmosphereBackgroundPolicy.swift` | 音乐氛围背景能量平滑（上升 400ms、下降 900ms，非有限值归零防整屏闪烁） |
| `audio/screen/MusicDetailScreen.kt` | `Features/Audio/MusicDetailScreenPolicy.swift` | AU 音频入口（按 sid 加载、页面活跃才订阅；离开页面播放器继续播放） |
| `audio/screen/MusicMoreMenuEntry.kt` | `Features/Audio/MusicMoreMenuEntry.swift` | 音乐播放器更多菜单分组/条目/界面风格支持判定与自定义排序分组 |
| `audio/screen/MusicPlayerChromePolicy.kt` | `Features/Audio/MusicPlayerChromePolicy.swift` | 音乐播放器界面风格/封面样式/播放与切歌按钮尺寸 |
| `audio/screen/MusicPlayerContent.kt` | `Features/Audio/MusicPlayerContentPolicy.swift` | 音乐播放材质（3 材质、0.45 亮度阈值、主题 token 互换、容器/边框/强调色对比与封面罩 0.18/0.34/0.50） |
| `audio/screen/MusicPlayerIcons.kt` | `Features/Audio/MusicPlayerIconsPolicy.swift` | 音乐播放器自绘图标（24dp 视口、圆角剪影与播放/暂停光学居中） |
| `audio/screen/MusicPlayerLayoutPolicy.kt` | `Features/Audio/MusicPlayerLayoutPolicy.swift` | 音乐播放器页签/封面风格/布局选择/折叠屏分屏度量/上下陈列与封面尺寸 |
| `audio/screen/MusicPlayerVisualPolicy.kt` | `Features/Audio/MusicPlayerVisualPolicy.swift` | 音乐播放器分页/播放模式图标/歌词聚焦/液态玻璃与封面流变换 |
| `audio/screen/MusicTurntableMotionPolicy.kt` | `Features/Audio/MusicTurntableMotionPolicy.swift` | 唱针播放/静止角度、搓盘 dp→ms 换算 ±60s、2s 离散刻度与提示格式 |
| `audio/screen/MusicWavyProgressPolicy.kt` | `Features/Audio/MusicWavyProgressPolicy.swift` | 音乐波浪进度条显示条件、常量与进度值/比例互转 |
| `audio/screen/MusicWavySlider.kt` | `Features/Audio/MusicWavySliderPolicy.swift` | 音乐波浪进度滑杆（点击拖动定位、进度钳制、抖动相位、松手跳转与条高规格） |
| `audio/screen/PlayHistorySheet.kt` | `Features/Audio/PlayHistorySheetPolicy.swift` | 播放历史面板（列表当前播放标记、清空确认、空态与加载更多） |
| `audio/screen/PodcastListenLayoutPolicy.kt` | `Features/Audio/PodcastListenLayoutPolicy.swift` | 播客进度跳转/速度标签/播放模式/封面与卡片尺寸/竖滑同步 |
| `audio/screen/PodcastListenPlayerPage.kt` | `Features/Audio/PodcastListenPlayerPagePolicy.swift` | 播客收听页（三布局内边距 16/36/56/18dp、状态栏/导航栏开关与 12dp 紧凑间距） |
| `audio/viewmodel/ListenVideoCollectionViewModel.kt` | `Features/Audio/ListenVideoCollectionStatePolicy.swift` | 听视频合集状态（黑名单过滤、播放选中解析、后台队列每批 10 条刷新、切换合集取消旧任务） |
| `audio/viewmodel/ListenVideoViewModel.kt` | `Features/Audio/ListenVideoViewModelPolicy.swift` | 听视频库 ViewModel（状态默认值与 PLAYLISTS 分区、后台/页面暂停门控、账号切换重载与重置、索引进度与黑名单过滤计数、详情与专辑预览门控） |
| `audio/viewmodel/MusicViewModel.kt` | `Features/Audio/MusicStatePolicy.swift` | 音乐播放状态（当前曲目/队列/播放态、歌词加载与候选、错误、循环随机与下一曲） |
| `bangumi/BangumiCardTransition.kt` | `Features/Bangumi/BangumiCardTransitionPolicy.swift` | 番剧卡片/剧集封面打开播放页的来源快照目标与非玻璃列表回调保留 |
| `bangumi/BangumiCurrentPlaybackTracker.kt` | `Features/Bangumi/BangumiCurrentPlaybackTracker.swift` | 详情与播放器共享当前番剧/剧集身份 |
| `bangumi/BangumiDashManifestPolicy.kt` | `Features/Bangumi/BangumiDashManifestPolicy.swift` | 为 web/PUGV DASH URL 生成设备内 MPD 的参数决策（保留缺失 segment_base 的音频轨） |
| `bangumi/BangumiDetailHeroBackdrop.kt` | `Features/Bangumi/BangumiDetailHeroBackdropPolicy.swift` | 番剧详情头图折叠比例（首项之后恒为 1）与动效开关组合 |
| `bangumi/BangumiDetailScreen.kt` | `Features/Bangumi/BangumiDetailScreenSpecPolicy.swift` | 番剧详情页（剧集列数按最小 104dp、排序 ASC/DESC、选中高亮与关键词过滤、四态分支、追番动作、进度条显隐、头部 320dp 与封面 120dp/0.75、片头遮罩 0.3..0.8） |
| `bangumi/BangumiEntryNavigation.kt` | `Features/Bangumi/BangumiEntryNavigationPolicy.swift` | 点击即导航：详情路由转播放路由并保留 seasonId/epId/mediaId |
| `bangumi/BangumiHubBlurPolicy.kt` | `Features/Bangumi/BangumiHubBlurPolicy.swift` | 追番 Hub 顶栏/底栏磨砂捕获时机（骨架屏分支不捕获） |
| `bangumi/BangumiHubContent.kt` | `Features/Bangumi/BangumiHubContentPolicy.swift` | 番剧中心（海报 0.75 宽高比、网格滚动三元组编解码与频道 pager 初始/切换判定） |
| `bangumi/BangumiHubSkeletons.kt` | `Features/Bangumi/BangumiHubSkeletonsPolicy.swift` | 番剧中心骨架（横幅、标签行、网格卡片数与标题行、静态占位块） |
| `bangumi/BangumiHubViewModel.kt` | `Features/Bangumi/BangumiHubViewModelPolicy.swift` | 番剧中心 ViewModel（六类分页/主页/索引/追番管理/搜索状态、频道与分类映射 BANGUMI/CINEMA_ALL、分页守卫与页码递增、账号代数重置、搜索页回溯、追番选择与变更门控） |
| `bangumi/BangumiPlayerFactory.kt` | `Features/Bangumi/BangumiPlayerFactoryPolicy.swift` | 番剧播放器工厂（主线程 Looper、扩展渲染 ON、音频渲染器/解码偏好/诊断、动态调度与主线程绑定） |
| `bangumi/BangumiPlayerOverlayPolicy.kt` | `Features/Bangumi/BangumiPlayerOverlayPolicy.swift` | 番剧播放浮层：快进 90s、画质标签/选项、选集分页、待播态与控制栏/进度保存门控 |
| `bangumi/BangumiPlayerScreen.kt` | `Features/Bangumi/BangumiPlayerScreenPolicy.swift` | 番剧播放页（入口槽按季:集复用判定、加载占位、提示浮层按 87009/-101 分流、进入播放自动全屏门控、课程下载弹层显隐与进度比例） |
| `bangumi/BangumiPlayerViewModel.kt` | `Features/Bangumi/BangumiPlayerViewModelPolicy.swift` | 番剧播放 ViewModel（登录与 VIP 判定、缓存恢复门控含 URL 非空与已附加媒体数 0、三态与 Error 三标记、收藏夹状态集合对比、外部播放列表构建与标题/时长/封面回退、起始索引回退 0） |
| `bangumi/BangumiReviewCard.kt` | `Features/Bangumi/BangumiReviewCardPolicy.swift` | 番剧剧评卡（星级填充/描边、赞踩选中态、剧透折叠展开、可选中文本与长按复制） |
| `bangumi/BangumiReviewScreen.kt` | `Features/Bangumi/BangumiReviewScreenPolicy.swift` | 番剧评论页（LONG/SHORT 双列表与各自折叠进度、mediaId 排序表、缓存项 items/nextCursor/hasMore/count、默认排序 0、表头折叠比例公式、加载更多门控与空/错误条件） |
| `bangumi/BangumiScreen.kt` | `Features/Bangumi/BangumiScreenSpecPolicy.swift` | 番剧频道入口（initialType 默认 1、卡片转场宿主回调集、backEnabled=hubVisible、顶栏玻璃/渐进/淡出三种渲染模式判定、导航栏与状态栏内边距、搜索与返回顶部） |
| `bangumi/BangumiTimelineScreen.kt` | `Features/Bangumi/BangumiTimelineScreenPolicy.swift` | 番剧时间表页（按星期筛选、时间排序、回到今天、可播状态、空态与骨架） |
| `bangumi/BangumiViewModel.kt` | `Features/Bangumi/BangumiViewModelPolicy.swift` | 番剧 ViewModel（五类状态密封态、显示模式默认 LIST、分页/刷新互斥与取消、搜索空词跳过、追番会话保持、时间线与详情态判定、错误回退 w15_load_failed） |
| `bangumi/HomeBangumiTabPage.kt` | `Features/Bangumi/BangumiHubTabPagePolicy.swift` | 首页番剧 Tab 页（状态栏内边距消费、顶栏高度、标签指示位置与消息提示挂载） |
| `bangumi/MyFollowStats.kt` | `Features/Bangumi/MyFollowStats.swift` | 追番/追剧总数模型与类型总数查询；已在 BangumiModel.loadFollowed 中按当前类型更新 |
| `bangumi/policy/BangumiEpisodeSkipPolicy.kt` | `Features/Bangumi/BangumiEpisodeSkipPolicy.swift` | 片头/片尾跳过区间解析与已跳过标记动作判定 |
| `bangumi/policy/BangumiFollowStatusPolicy.kt` | `Features/Bangumi/BangumiFollowStatusPolicy.swift` | 追番状态选项/合并解析/分页预加载与目标集追番状态回查 |
| `bangumi/policy/BangumiHubPolicy.kt` | `Features/Bangumi/BangumiHubPolicy.swift` | 番剧频道/索引筛选、搜索分类过滤、返回动作、时间表合并与分页去重 |
| `bangumi/policy/BangumiPlaybackUrlPolicy.kt` | `Features/Bangumi/BangumiPlaybackUrlPolicy.swift` | 收集番剧 Durl 可播放 URL（主 URL 或首个非空备用 URL） |
| `bangumi/policy/BangumiResumePolicy.kt` | `Features/Bangumi/BangumiResumePolicy.swift` | 番剧集选择、续播位置与心跳上报条件 |
| `bangumi/policy/BangumiSeasonActionPolicy.kt` | `Features/Bangumi/BangumiSeasonActionPolicy.swift` | 番剧动作 seasonId、元信息 chips、限制标签、评论/弹幕权限与扩展内容标题 |
| `bangumi/policy/BangumiUiPolicy.kt` | `Features/Bangumi/BangumiUiPolicy.swift` | 番剧字号/播放器内边距/全屏与方向/分集分页窗口与顺序映射 |
| `bangumi/policy/CourseNavigationPolicy.kt` | `Features/Bangumi/CourseNavigationPolicy.swift` | 从课程链接解析 seasonId/epId（ss/season/season_id 与 ep/ep_id） |
| `bangumi/policy/MyFollowPolicy.kt` | `Features/Bangumi/MyFollowPolicy.swift` | 我的追番类型/请求类型、各列表项稳定业务 key 与 Kotlin hashCode 对齐的懒加载 key |
| `bangumi/policy/MyFollowStatsDetailPolicy.kt` | `Features/Bangumi/MyFollowStatsDetailPolicy.swift` | 当前类型总数、已加载数量/进度与追番/追剧占比计算；已接入我的追番页加载进度显示 |
| `bangumi/policy/MyFollowWatchInsightPolicy.kt` | `Features/Bangumi/MyFollowWatchInsightPolicy.swift` | 追番观看进度解析、在追/看完/未看/更新/会员计数与平均进度估算 |
| `bangumi/ui/detail/BangumiDetailComponents.kt` | `Features/Bangumi/BangumiDetailComponentsPolicy.swift` | 番剧详情组件（每集进度 0..1 与空值条件、头部 320dp 与 0.3→0.8 渐变、封面 120dp 0.75、评分与统计文案、追番按钮两态、季度选择器条件与不重复点击） |
| `bangumi/ui/detail/BangumiDetailEpisodePanels.kt` | `Features/Bangumi/BangumiDetailEpisodePanelsPolicy.swift` | 番剧详情剧集面板（正片/SP 分组、当前集高亮、倒序、可播判定与空态） |
| `bangumi/ui/list/BangumiListComponents.kt` | `Features/Bangumi/BangumiListComponentsPolicy.swift` | 番剧列表组件（网格 3/4/5 列、卡片封面比例、评分/更新信息、空态与骨架） |
| `bangumi/ui/player/BangumiCollapsedPlayerBar.kt` | `Features/Bangumi/BangumiCollapsedPlayerBarPolicy.swift` | 番剧折叠播放条（返回、标题、播放/暂停、展开；56dp 高度与 96dp 缩略图） |
| `bangumi/ui/player/BangumiCommentPanel.kt` | `Features/Bangumi/BangumiCommentPanelPolicy.swift` | 番剧评论面板（46dp 头高、玻璃/渐进模糊/实色头三态、排序栏隐藏与标题折叠进度） |
| `bangumi/ui/player/BangumiEpisodeBadge.kt` | `Features/Bangumi/BangumiEpisodeBadgePolicy.swift` | 选集权限角标样式（会员图标/免费/预告/强调色） |
| `bangumi/ui/player/BangumiEpisodeChoices.kt` | `Features/Bangumi/BangumiEpisodeChoicesPolicy.swift` | 番剧选集（剧集列表、当前集高亮、宽屏两列、来源切换与滚动定位当前集） |
| `bangumi/ui/player/BangumiIntroductionPanel.kt` | `Features/Bangumi/BangumiIntroductionPanelPolicy.swift` | 番剧简介面板（介绍/详情标签、垂直优先翻页、关闭与返回拦截） |
| `bangumi/ui/player/BangumiLargeScreenLayout.kt` | `Features/Bangumi/BangumiLargeScreenLayoutPolicy.swift` | 番剧播放页大屏布局（宽屏双栏/折叠铰链判定、铰链视差、回退磨砂面板与内容深色主题） |
| `bangumi/ui/player/BangumiPlayerComponents.kt` | `Features/Bangumi/BangumiPlayerComponentsPolicy.swift` | 番剧播放器组件（手势五态仲裁、画质选项与当前标签、迷你与细进度条比例含缓冲值、长按 2 倍速状态切换、封面占位与迷你进度条显隐） |
| `bangumi/ui/player/BangumiPlayerContent.kt` | `Features/Bangumi/BangumiPlayerContentPolicy.swift` | 番剧播放内容（4 展示模式、默认配置、下载进度 -1 哨兵与回复分享上下文） |
| `bangumi/ui/player/BangumiPlayerFeatures.kt` | `Features/Bangumi/BangumiPlayerFeaturesPolicy.swift` | 番剧播放页特性（字幕轨与自动偏好、前台恢复刷新、亮度音量拖动与控制延迟隐藏） |
| `bangumi/ui/player/BangumiPlayerForegroundRecovery.kt` | `Features/Bangumi/BangumiPlayerForegroundRecoveryPolicy.swift` | 番剧播放器回前台恢复（延迟重建 Surface、1.5s 超时、尝试次数与播放位置保持） |
| `bangumi/ui/player/BangumiPlayerOverlayHost.kt` | `Features/Bangumi/BangumiPlayerOverlayHostPolicy.swift` | 番剧覆盖层宿主（约 60 项入参、快进目标钳制、画质标签取接受表、倍速列表、分P前进/后退边界、不喜欢动作显隐与不支持动作文案） |
| `bangumi/ui/player/BangumiPlayerSkeleton.kt` | `Features/Bangumi/BangumiPlayerSkeletonPolicy.swift` | 番剧播放页加载骨架（静态占位、评论模式判定、16dp 边距 20dp 间距、禁滚动清理语义） |
| `bangumi/ui/player/BangumiPortraitIntroduction.kt` | `Features/Bangumi/BangumiPortraitIntroductionPolicy.swift` | 番剧竖屏简介区（紧凑 68dp/竖屏 115dp 海报、剧集横向列表、当前集高亮与点击跳转） |
| `cast/BiliPaiMediaRoute2ProviderService.kt` | `Features/Plugin/MediaRoute2ProviderServicePolicy.swift` | 系统媒体路由提供者（附近设备映射 MediaRoute2 路由、发现偏好、会话创建与 SDK 30+ 门槛） |
| `cast/DeviceListDialog.kt` | `Features/Plugin/DeviceListDialogPolicy.swift` | 投屏设备列表弹窗（多插件路由汇总、发现权限门槛、刷新空态、跳过已连接与选择设备） |
| `cast/LocalNetworkAccessPolicy.kt` | `Features/Plugin/LocalNetworkAccessPolicy.swift` | 本地网络权限需求分档与授权检查 |
| `cast/LocalProxyServer.kt` | `Features/Plugin/LocalProxyServerPolicy.swift` | 投屏本地代理（默认端口 8901、局域网 IPv4、/proxy?url= 编码、B 站域名白名单与 Range） |
| `cast/OutputSwitcherRoutePolicy.kt` | `Features/Settings/OutputSwitcherRoutePolicy.swift` | DLNA/近场路由 ID、设备类型、发现门控与失败原因 |
| `cast/SsdpCastClient.kt` | `Features/Plugin/SsdpCastClientPolicy.swift` | SSDP/DLNA 投屏（前台 1s/后台 5s 轮询、30s 无传输无进度判结束、STOPPED 需连续 2 次采样） |
| `cast/SsdpDevicePresentationPolicy.kt` | `Features/Plugin/SsdpDevicePresentationPolicy.swift` | SSDP 渲染器广告识别/偏好、设备去重与可见设备标题/副标题解析 |
| `cast/SsdpDiscovery.kt` | `Features/Plugin/SsdpDiscoveryPolicy.swift` | DLNA SSDP 发现（组播 239.255.255.250:1900、8s 超时、1.5s 重发 M-SEARCH、优选 Wi-Fi/组播锁） |
| `cast/SsdpLocalNetworkPolicy.kt` | `Features/Settings/SsdpLocalNetworkPolicy.swift` | SSDP/DLNA 本地网络评分、候选绑定选择与发现消息判定 |
| `category/CategoryScreen.kt` | `Features/Category/CategoryScreenSpecPolicy.swift` | 分区视频页（LRU 4 分类缓存、同 tid 跳过门控、刷新页码重置、请求拦截组合条件、generation 递增、空态与错误判定、骨架条件） |
| `comment/CommentDetailScreen.kt` | `Features/Comment/CommentDetailScreenPolicy.swift` | 评论详情页（根评论定位、加载错误态、浏览器打开链接、返回处理与子回复计数） |
| `comment/CommentDetailViewModel.kt` | `Features/Comment/CommentDetailViewModelPolicy.swift` | 评论详情 ViewModel（子回复过滤/排序/分页、点赞与点踩集合、输入与草稿与发送态、风控检查门控 oid/rpid>0 与参数、发送后按会话合并与总数回写、不可用楼层判定） |
| `comment/CommentLikeFeedback.kt` | `Features/Comment/CommentLikeFeedbackPolicy.swift` | 失败始终提示、成功按提示条开关显示；已接入 CommentModel.toggleLike、评论页提示与评论屏蔽设置开关 |
| `comment/CommentPagingSession.kt` | `Features/Detail/CommentPagingPolicy.swift` | 评论分页请求推进、防环与分页状态发布 |
| `comment/SentCommentReplyStore.kt` | `Features/Detail/SentCommentReplyStore.swift` | 按评论主体暂存已发送根评论/楼中楼预览、计数与删除/反应合并 |
| `comment/SubReplyPagingSource.kt` | `Features/Detail/SubReplyPagingPolicy.swift` | 楼中楼游标分页键推进、缺失/卡死游标校验与历史偏移记录 |
| `comment/dualengine/DualEngineLocalOnnx.kt` | `Features/Comment/DualEngineLocalOnnxPolicy.swift` | 本地 ONNX 打分（最大序列 192、分块批 24、空闲 60 秒卸载模型、mtime 变化触发重载） |
| `comment/dualengine/DualEngineModelStore.kt` | `Features/Comment/DualEngineModelStorePolicy.swift` | 双引擎模型包存储（MISSING/DOWNLOADING/READY/FAILED、下载进度、来源切换与互斥写入） |
| `comment/dualengine/DualEngineOrtLoader.kt` | `Features/Comment/DualEngineOrtLoaderPolicy.swift` | 双引擎 ONNX Runtime 本地加载（runtime 目录两个 .so 存在且 >1KB、互斥加载、失败不崩溃） |
| `comment/dualengine/DualEngineRuntime.kt` | `Features/Comment/DualEngineRuntimePolicy.swift` | 双引擎运行时安装契约（模型目录、批量评分闭包注入与就绪检查） |
| `comment/visibility/PostedCommentVisibility.kt` | `Features/Comment/PostedCommentVisibilityPolicy.swift` | 已发布评论可见性检测（按账号/内容/评论 ID 隔离；轮询欺诈状态；切账号不复用） |
| `common/ListLoadError.kt` | `Design/Palette.swift` | iOS 等效为 FeedStateView（错误消息 + 重试按钮），已在首页/搜索/下载等列表复用 |
| `common/VideoLazyKeyPolicy.kt` | `Features/Common/VideoLazyKeyPolicy.swift` | 按 bvid/id/aid/cid 身份 + 位置索引生成唯一懒加载 key；已接入 HomeFeedView 推荐视频网格 |
| `download/BatchDownloadCandidateLoader.kt` | `Features/Download/BatchDownloadCandidateLoaderPolicy.swift` | 仅补取缺少分 P 的稿件详情、最多 4 并发、失败集合与详情合并 |
| `download/BatchDownloadCandidatePolicy.kt` | `Features/Download/BatchDownloadCandidatePolicy.swift` | 批量下载候选构建（番剧季/分 P/普通视频）、选择定位与已完成任务重新归组 |
| `download/BatchDownloadDialog.kt` | `Features/Download/BatchDownloadDialogSpecPolicy.swift` | 批量下载弹层（可选画质追加音频项、偏好初始化失败不渲染、展开失败重试条件、VIP 画质判定、候选加载与提示分支、确认载荷与选中摘要） |
| `download/BatchDownloadDialogLayoutPolicy.kt` | `Features/Download/BatchDownloadDialogLayoutPolicy.swift` | 批量下载弹窗最大高度与候选列表高度区间计算 |
| `download/BatchDownloadQueuePolicy.kt` | `Features/Download/BatchDownloadQueuePolicy.swift` | 批量入队结果模型与已加入/已存在/失败汇总文案 |
| `download/BatchDownloadSelectionPolicy.kt` | `Features/Download/BatchDownloadSelectionPolicy.swift` | 批量下载候选全选、反选、仅未下载选择与确认可用判断 |
| `download/DirectorySelectionDialog.kt` | `Features/Download/DirectorySelectionDialogPolicy.swift` | 下载目录选择弹窗（当前路径/上级/子目录列表、进入返回、当前目录可选与新目录按钮可用） |
| `download/DownloadAssetPolicy.kt` | `Features/Download/DownloadAssetPolicy.swift` | 分块范围/完成校验、Content-Range 解析与下载资产状态摘要 |
| `download/DownloadCdnPolicy.kt` | `Features/Download/DownloadCdnPolicy.swift` | 下载 CDN 候选/备份、纯音频批量音轨与切换 CDN 判定 |
| `download/DownloadCleanupPolicy.kt` | `Features/Download/DownloadCleanupPolicy.swift` | 生成视频/音频/封面/续传 data/part/source 清理目标；已接入 DownloadManager.delete |
| `download/DownloadDanmakuAssetService.kt` | `Features/Download/DownloadDanmakuAssetServicePolicy.swift` | 下载弹幕资产（本地弹幕清单字段、标准/特殊分片拆分、分片数解析、强制重下与结果路径） |
| `download/DownloadForegroundServicePolicy.kt` | `Features/Download/DownloadForegroundServicePolicy.swift` | Android 前台服务类型与 Android 15 数据同步超时预算 |
| `download/DownloadListNavigationPolicy.kt` | `Features/Download/DownloadListNavigationPolicy.swift` | 下载任务离线/在线点击目标、全部暂停/继续包含条件与离线文件解析 |
| `download/DownloadListQueryPolicy.kt` | `Features/Download/DownloadListQueryPolicy.swift` | 下载列表筛选/排序、多词查询与分 P/合集分组键 |
| `download/DownloadListScreen.kt` | `Features/Download/DownloadListScreenPolicy.swift` | 下载列表存储字节格式化（B/KB/MB/GB 与 0/0/1/2 位小数） |
| `download/DownloadManager.kt` | `Features/Download/DownloadManagerPolicy.swift` | 下载管理策略（1MB 封装器采样缓冲、206 Partial Content 与 Content-Range 校验、按输入上限解析采样缓冲、Cookie 仅 https 媒体域、下载客户端按代理修订号缓存重建） |
| `download/DownloadMultiPartGroupItem.kt` | `Features/Download/DownloadMultiPartGroupItemPolicy.swift` | 多 P/合集下载行（合集 标题·集标签 拼接、P序号·标题 与补全三条件） |
| `download/DownloadPersistencePolicy.kt` | `Features/Download/DownloadPersistencePolicy.swift` | 恢复任务状态归一化（活跃状态回 queued、完成态修正、进度清洗）与关键字段变更判定；已接入 DownloadManager 初始化恢复 |
| `download/DownloadPreferenceControls.kt` | `Features/Download/DownloadPreferenceStatePolicy.swift` | 下载偏好状态（画质选择、弹幕/字幕勾选默认取上次记忆值，未记忆默认开启） |
| `download/DownloadPreferencePolicy.kt` | `Features/Download/DownloadPreferencePolicy.swift` | 纯音频 quality=0 选项追加与按偏好画质解析 |
| `download/DownloadProgressUpdateGate.kt` | `Features/Download/DownloadProgressUpdateGate.swift` | 进度单调递增、相同值去重、200ms 最小更新间隔（完成/总量变化除外）；已接入 ResumableFileDownloader 进度回调 |
| `download/DownloadQualityDialog.kt` | `Features/Download/DownloadQualityDialogPolicy.swift` | 下载清晰度选择弹窗（VIP 清晰度判定、选项选中与确认回传） |
| `download/DownloadQueuePolicy.kt` | `Features/Download/DownloadQueuePolicy.swift` | 活动任务判定、排队任务选择、30 分钟过期地址刷新阈值与限速时间片计算；已接入暂停判定、队列调度与过期播放地址刷新 |
| `download/DownloadRequestHeaders.kt` | `Features/Download/DownloadRequestHeaders.swift` | 按 SESSDATA/bili_jct/buvid3 组装 Cookie 与 UA/Referer 下载请求头；已接入 DownloadManager.run |
| `download/DownloadResumePolicy.kt` | `Features/Download/DownloadResumePolicy.swift` | 按已存在字节/总字节/Range 支持解析断点续传计划 |
| `download/DownloadRetryPolicy.kt` | `Features/Download/DownloadRetryPolicy.swift` | 30s/60s 两级自动重试退避、可重试网络错误与 408/429/5xx 判定；已接入 DownloadManager 队列等待与失败重试 |
| `download/DownloadSplitArchive.kt` | `Features/Download/DownloadSplitArchive.swift` | 分离视频/音频轨写入不压缩 ZIP（video.mp4、audio.m4a）并逐块检查取消 |
| `download/DownloadSponsorSnapshot.kt` | `Features/Download/DownloadSponsorSnapshot.swift` | 空降片段缓存快照模型与本地来源/已同源快照时跳过下载判定 |
| `download/DownloadStoragePolicy.kt` | `Features/Download/DownloadStoragePolicy.swift` | 下载/导出文件名清洗、结构化命名、目录与展示路径 |
| `download/DownloadSubtitleAssetService.kt` | `Features/Download/DownloadSubtitleAssetServicePolicy.swift` | 下载字幕资产（词级时间戳与字幕条记录、轨道条目 trackKey/id/idStr/lan、取消透传） |
| `download/DownloadTask.kt` | `Features/Download/DownloadTaskModelPolicy.swift` | 下载任务生命周期状态（排队/等待/下载/合并/完成/失败/暂停）与选项默认值、进度和迁移校验 |
| `download/DownloadTaskPresentationPolicy.kt` | `Features/Download/DownloadTaskPresentationPolicy.swift` | 剧集标签为空或与标题重复时返回 nil 的次级文案解析 |
| `download/DownloadTaskProgressPolicy.kt` | `Features/Download/DownloadProgressPolicy.swift` | 进度值 finite/0..1 清洗与向下取整百分比；已接入下载回调与任务进度更新 |
| `download/DownloadTelemetry.kt` | `Features/Download/DownloadTelemetry.swift` | 下载阶段/结果/失败原因分类与采集代际记录 |
| `download/DownloadTrackIntegrity.kt` | `Features/Download/DownloadTrackIntegrity.swift` | 下载轨道大小/SHA-256 校验（媒体轨可读性由 AVFoundation 侧校验） |
| `download/DownloadTrackMuxer.kt` | `Features/Download/DownloadTrackMuxerPolicy.swift` | 下载音视频轨道合并（非 AAC 音频或 Dolby Vision 保留分离轨道；MIME 归一；失败清理与取消透传） |
| `download/DownloadWorker.kt` | `Features/Download/DownloadWorkerPolicy.swift` | 后台下载 Worker（任务 ID 入参、video_download 标签、按任务通知 ID、IO/超时重试与其他失败） |
| `download/FeedBatchDownload.kt` | `Features/Download/FeedBatchDownloadPolicy.swift` | 信息流批量下载（BV 开头且非番剧/图集/剧集才可批量、失败项与报告结构） |
| `download/OfflineEpisodeQueuePolicy.kt` | `Features/Download/OfflineEpisodeQueuePolicy.swift` | 离线剧集队列去重排序、集数解析、显示标题与播完后续播 |
| `download/OfflinePlaybackErrorPolicy.kt` | `Features/Download/OfflinePlaybackErrorPolicy.swift` | 离线播放文件丢失/无权限/损坏/解码失败/通用错误提示与可重试标记 |
| `download/OfflinePlaybackSessionPolicy.kt` | `Features/Download/OfflinePlaybackSessionPolicy.swift` | 离线播放会话注册条件、元数据与迷你播放器负载 |
| `download/OfflineSponsorPlayback.kt` | `Features/Download/OfflineSponsorPlaybackPolicy.swift` | 离线 SponsorBlock 片段解析（数据源模式、同 serverBaseUrl 才用远端快照、跳过目标） |
| `download/OfflineVideoPlaybackPolicy.kt` | `Features/Download/OfflineVideoPlaybackPolicy.swift` | 离线播放横竖屏方向、seek 后恢复播放、进度持久化与弹幕控制可见性 |
| `download/OfflineVideoPlayerScreen.kt` | `Features/Download/OfflineVideoPlayerScreenPolicy.swift` | 离线播放页（持久化 scope、offline:{taskId} 弹幕键、方向弹幕范围与反馈非空门控） |
| `download/OfflineVideoRoutingPolicy.kt` | `Features/Download/OfflineVideoRoutingPolicy.swift` | 无网络时按 bvid/cid 从已完成下载任务选择离线播放任务 |
| `download/ResumableAssetDownloader.kt` | `Features/Download/ResumableAssetDownloaderPolicy.swift` | 可续传资源下载（8MB 并行阈值、最多 4 分片、Range 续传、EOF 重试与 SHA-256） |
| `dynamic/DynamicAccountCachePolicy.kt` | `Features/Dynamic/DynamicAccountCachePolicy.swift` | 按账号 mid 隔离动态缓存存储名（无账号时 guest） |
| `dynamic/DynamicAuthorSearchPolicy.kt` | `Features/Dynamic/DynamicAuthorSearchPolicy.swift` | 动态关注 UP 搜索预填、拼音匹配、排序与联想模型 |
| `dynamic/DynamicBackToTopPolicy.kt` | `Features/Dynamic/DynamicBackToTopPolicy.swift` | 动态页回到顶部/刷新动作计划与回到顶部按钮显示阈值 |
| `dynamic/DynamicBottomBarScrollPolicy.kt` | `Features/Discover/DynamicBottomBarScrollPolicy.swift` | 列表底栏向下滚动隐藏、近顶显示与方向反转重新累计 |
| `dynamic/DynamicCommentLoadPolicy.kt` | `Features/Dynamic/DynamicCommentLoadPolicy.swift` | 动态评论每页 30 条、多候选补拉择优与触底加载更多门控 |
| `dynamic/DynamicCommentReplyPolicy.kt` | `Features/Dynamic/DynamicCommentReplyPolicy.swift` | 动态评论回复目标、删除/替换与点赞/点踩本地状态 |
| `dynamic/DynamicContentFilterProjection.kt` | `Features/Dynamic/DynamicContentFilterProjection.swift` | 动态时间线与用户投稿共用屏蔽规则判定（黑名单用户/关键词/过滤范围） |
| `dynamic/DynamicDeferredStartupPolicy.kt` | `Features/Dynamic/DynamicDeferredStartupPolicy.swift` | 动态启动占位状态与延迟缓存应用门控 |
| `dynamic/DynamicDeletePolicy.kt` | `Features/Dynamic/DynamicDeletePolicy.swift` | 三点菜单删除动作解析、参数回退与删除弹窗默认文案 |
| `dynamic/DynamicDetailScreen.kt` | `Features/Dynamic/DynamicDetailScreenPolicy.swift` | 动态详情页（分栏/单栏判定、评论文本模糊、加载更多门控、删除动作、图片预览锚点、评论计数增减、回复确认与布局最大宽、非本人菜单 report/hide） |
| `dynamic/DynamicDetailViewModel.kt` | `Features/Dynamic/DynamicDetailStatePolicy.swift` | 动态详情状态机（Loading/Success/Error；导航条目持有不随子页重启；Opus 按需补拉） |
| `dynamic/DynamicFeedFilterPolicy.kt` | `Features/Dynamic/DynamicFeedFilterPolicy.swift` | 动态类型过滤状态（转发/抽奖/商品/预约/专栏/直播推荐/充电专属）与作者分组过滤 |
| `dynamic/DynamicForwardCountPolicy.kt` | `Features/Dynamic/DynamicForwardCountPolicy.swift` | 转发确认后本地动态卡片计数乐观 +1 |
| `dynamic/DynamicIncrementalRefreshPolicy.kt` | `Features/Dynamic/DynamicIncrementalRefreshPolicy.swift` | 动态增量刷新重叠检测、边界/分隔索引、关注 TTL 与按 UP 过滤页签判定 |
| `dynamic/DynamicInteractionPolicy.kt` | `Features/Dynamic/DynamicInteractionPolicy.swift` | 动态评论分页结果应用门控、视频/番剧/专栏 Tab 收录判定与评论主体解析 |
| `dynamic/DynamicLayoutPolicy.kt` | `Features/Dynamic/DynamicLayoutSpecPolicy.swift` | 动态布局（视频卡恒纵向、时间线 1840/360/18/6、顶栏 14/20/50、侧栏 68/60、指示器有限值钳制与 12/8 卡片间距） |
| `dynamic/DynamicLikeCountPolicy.kt` | `Features/Dynamic/DynamicLikeCountPolicy.swift` | 点赞请求门控、点赞状态解析与本地计数/状态乐观增减 |
| `dynamic/DynamicPagingSource.kt` | `Features/Dynamic/DynamicPagingPolicy.swift` | 动态时间线偏移分页防环、刷新保留旧尾与页面交互回填合并 |
| `dynamic/DynamicReturnAutoRefreshPolicy.kt` | `Features/Dynamic/DynamicReturnAutoRefreshPolicy.swift` | 返回动态页自动刷新阈值、更新检测条件与自动回顶刷新条件 |
| `dynamic/DynamicScreen.kt` | `Features/Dynamic/DynamicScreenPolicy.swift` | 动态页（SIDEBAR/HORIZONTAL 两布局、六页签索引、选中 UP 时 0/1/3 页签切换专属瀑布流状态键、渠道目标计数、反馈空串过滤、待分享键与页面激活判定） |
| `dynamic/DynamicScreenStatePolicy.kt` | `Features/Dynamic/DynamicScreenStateSpecPolicy.swift` | 动态页状态投影（不感兴趣 id 去重保留末 500、用户流与时间线投影判定、页签 1/2/3 过滤、顶部额外间距公式含 96dp 用户列保留、可见与屏蔽过滤） |
| `dynamic/DynamicSidebarAvatarPrefetch.kt` | `Features/Dynamic/DynamicSidebarAvatarPrefetchPolicy.swift` | 关注侧栏可见用户相邻头像预取（空可见身份不发起预取） |
| `dynamic/DynamicStatusPalette.kt` | `Features/Dynamic/DynamicStatusPalette.swift` | 动态点赞状态颜色（Miuix 主色/其余 tertiary） |
| `dynamic/DynamicTabPolicy.kt` | `Features/Dynamic/DynamicTabPolicy.swift` | 动态页签规格、可见性/排序、切换保护、分页 key 与指示器位置 |
| `dynamic/DynamicTimelineRequestPolicy.kt` | `Features/Dynamic/DynamicTimelineRequestPolicy.swift` | 动态时间线请求类型与令牌匹配判定（单令牌与按类型令牌表） |
| `dynamic/DynamicUpUpdateWindowPolicy.kt` | `Features/Dynamic/DynamicUpUpdateWindowPolicy.swift` | 关注 UP 更新时间窗（今天/24 小时/3 天/7 天/自定义）与更新摘要统计 |
| `dynamic/DynamicUserRequestPolicy.kt` | `Features/Dynamic/DynamicUserRequestPolicy.swift` | 按 UP 过滤动态/结果归属/可见项合并与自动加载判定 |
| `dynamic/DynamicViewModel.kt` | `Features/Dynamic/DynamicViewModelPolicy.swift` | 动态 ViewModel（关注页大小 50、启动加载计划与水合延迟 1200ms、更新基线推进条件、关注页数上限 1/3、加载完毕判定、SidebarUser/时间线分页态/UiState 字段、不感兴趣过滤、用户时间线刷新门控） |
| `dynamic/DynamicWallpaperPolicy.kt` | `Features/Dynamic/DynamicWallpaperPolicy.swift` | 动态页/列表壁纸保护色（亮度带范围、侧栏/玻璃最小遮罩、页面底图透明度） |
| `dynamic/components/ActionButton.kt` | `Features/Dynamic/ActionButtonPolicy.swift` | 动态操作按钮（点赞/投币/收藏/分享图标与激活态、万级计数、弹性按压与计数动画） |
| `dynamic/components/DrawGrid.kt` | `Features/Dynamic/DrawGridSpecPolicy.swift` | 动态九宫格（列数 1/2/3、间距 5dp 圆角 10dp、单图宽度占比/比例与尺寸公式、单元格宽、+N 角标与长图阈值 100/2.2、URL 补全 https 与 GIF 检测） |
| `dynamic/components/DrawGridLayoutPolicy.kt` | `Features/Dynamic/DrawGridLayoutPolicy.swift` | 动态九宫格列数/显示数/单图比例/长图徽标与间距 |
| `dynamic/components/DynamicAdaptiveSegmentedControl.kt` | `Features/Dynamic/DynamicAdaptiveSegmentedControlPolicy.swift` | 动态分段控件（空项不渲染、玻璃指示器适配标签、多选项才支持拖动选择） |
| `dynamic/components/DynamicArchiveBadgePolicy.kt` | `Features/Dynamic/DynamicArchiveBadgePolicy.swift` | 动态视频角标：充电专属优先，过滤空与投稿视频 |
| `dynamic/components/DynamicAuthorDecoration.kt` | `Features/Dynamic/DynamicAuthorDecorationPolicy.swift` | 动态作者装饰卡可见性、粉丝等级编号显示与文本色解析 |
| `dynamic/components/DynamicAuthorSearchDialog.kt` | `Features/Dynamic/DynamicAuthorSearchDialogPolicy.swift` | 动态作者搜索弹窗（初始关键词重建状态、匹配重算与查询变化重置列表、标题/关闭资源键） |
| `dynamic/components/DynamicCard.kt` | `Features/Dynamic/DynamicCardPolicy.swift` | 动态卡（6 行正文上限、展示状态默认与 Opus 块正文拼接 1./• 列表） |
| `dynamic/components/DynamicCardClickPolicy.kt` | `Features/Dynamic/DynamicCardClickPolicy.swift` | 动态卡片点击（BV/av 解析、图片身份去重、非详情 9 图预览与缩略/大图切换） |
| `dynamic/components/DynamicCardFoldPolicy.kt` | `Features/Dynamic/DynamicCardFoldPolicy.swift` | 动态置顶标/折叠条/风险提示条与相关动态精确展开、缺失重试合并 |
| `dynamic/components/DynamicCommentActionPolicy.kt` | `Features/Dynamic/DynamicCommentActionPolicy.swift` | 动态评论删除/举报/置顶能力与当前置顶状态解析 |
| `dynamic/components/DynamicCommentEntryBar.kt` | `Features/Dynamic/DynamicCommentEntryBarPolicy.swift` | 动态评论入口栏（点赞/收藏/分享计数与激活态、评论提示、禁评与写权门控） |
| `dynamic/components/DynamicCommentInputHost.kt` | `Features/Dynamic/DynamicCommentInputHostPolicy.swift` | 动态评论共享输入弹层宿主（草稿键前缀+会话；发送中禁用；与底部 Sheet 为兄弟节点） |
| `dynamic/components/DynamicCommentPreviewPolicy.kt` | `Features/Dynamic/DynamicCommentPreviewPolicy.swift` | 动态评论摘要可见项、点击参数合并与评论定位目标解析 |
| `dynamic/components/DynamicCommentSheet.kt` | `Features/Dynamic/DynamicCommentSheetPolicy.swift` | 动态评论浮层（选中且导航可见显示浮层、排序控件复用共享分段策略与骨架条数） |
| `dynamic/components/DynamicCreateReserveDialog.kt` | `Features/Dynamic/DynamicCreateReserveDialogPolicy.swift` | 动态创建直播预约弹窗（日期/时间选择、标题、开始时间约束、提交中禁用与校验） |
| `dynamic/components/DynamicCreateVoteDialog.kt` | `Features/Dynamic/DynamicCreateVoteDialogPolicy.swift` | 创建动态投票（问题与 2..10 选项校验、多选开关、时长档位、选项增删与提交禁用） |
| `dynamic/components/DynamicDateTimeDialog.kt` | `Features/Dynamic/DynamicDateTimeDialogPolicy.swift` | 动态发布时间选择弹窗（日期与时间输入校验、IME 适配、确认/取消与格式化） |
| `dynamic/components/DynamicDetailImageLayoutTransition.kt` | `Features/Dynamic/DynamicDetailImageLayoutTransitionPolicy.swift` | 动态详情图片布局切换（单图/多图网格缩放淡入淡出、进度、圆角与降动效） |
| `dynamic/components/DynamicDraftStore.kt` | `Features/Dynamic/DynamicDraftPolicy.swift` | 动态草稿图片约束（15MB 上限、MIME→扩展名、草稿键账号隔离）与清理决策 |
| `dynamic/components/DynamicEmoteCatalog.kt` | `Features/Dynamic/DynamicEmoteCatalogPolicy.swift` | 动态表情目录（按账号会话缓存短码映射、dynamic 先于 reply 合并、互斥加载与重试间隔） |
| `dynamic/components/DynamicFeedSkeletonCard.kt` | `Features/Dynamic/DynamicFeedSkeletonCardPolicy.swift` | 动态首屏骨架卡（固定 6 张、扫光渐变、头像圆/昵称条/正文行/媒体区结构规格） |
| `dynamic/components/DynamicFilterSheet.kt` | `Features/Dynamic/DynamicFilterSheetPolicy.swift` | 动态筛选面板（类型选项、选中/应用/重置、导航栏内边距与空选项禁用） |
| `dynamic/components/DynamicImageCropDialog.kt` | `Features/Dynamic/DynamicImageCropDialogPolicy.swift` | 动态图片裁剪弹窗（比例选择、裁剪框钳制与最小尺寸、输出尺寸计算、确认取消与安全区） |
| `dynamic/components/DynamicLinkCard.kt` | `Features/Dynamic/DynamicLinkCardSpecPolicy.swift` | 动态链接卡片（可点条件、封面尺寸差与占位、11 类回退标题、赛事 VS 与居中说明显隐、label 显隐与两行省略） |
| `dynamic/components/DynamicLinkCardPolicy.kt` | `Features/Dynamic/DynamicLinkCardPolicy.swift` | 动态附加内容统一卡片映射与预约/赛事 UI 解析 |
| `dynamic/components/DynamicMajorCardPolicy.kt` | `Features/Dynamic/DynamicMajorCardPolicy.swift` | 动态大卡模型（通用/音乐/课程/收藏夹/充电专属/屏蔽/不可用）与按钮文案解析 |
| `dynamic/components/DynamicMenuActionPolicy.kt` | `Features/Dynamic/DynamicMenuActionPolicy.swift` | 动态更多菜单能力、举报原因、管理动作分发、编辑草稿与富文本 Token 恢复 |
| `dynamic/components/DynamicPublishComposer.kt` | `Features/Dynamic/DynamicPublishComposerPolicy.swift` | 动态发布编辑器（18 图上限、token 追加与按编辑区间迁移、富文本问题区间同步） |
| `dynamic/components/DynamicPublishPickers.kt` | `Features/Dynamic/DynamicPublishPickersPolicy.swift` | 动态发布选择器（最多 9 图、选中移除、相册相机入口、重排与 IME 内边距） |
| `dynamic/components/DynamicReactionSheet.kt` | `Features/Dynamic/DynamicReactionSheetPolicy.swift` | 互动用户弹层（mid+action 去重、hasMore 条件、-101/-352/-403 错误、近尾 4 项自动加载与 560dp/44dp/索引键） |
| `dynamic/components/DynamicReserveCardSession.kt` | `Features/Dynamic/DynamicReserveCardSession.swift` | 动态预约卡片提交会话与预约结果回写模型 |
| `dynamic/components/DynamicRichTextPolicy.kt` | `Features/Dynamic/DynamicRichTextPolicy.swift` | 动态富文本（5 节点标签、6 链接前缀动作解析、#标签# 正则与 WEB/LINK/URL 话题判定） |
| `dynamic/components/DynamicSaveImage.kt` | `Features/Dynamic/DynamicSaveImagePolicy.swift` | 动态保存图片元数据规格（作者/标题/正文/链接/生成时间） |
| `dynamic/components/DynamicShareToMessageDialog.kt` | `Features/Dynamic/DynamicShareToMessagePolicy.swift` | 动态分享到消息（卡片 JSON 字段、type17 源 11/否则 2、正文 120 字与标题回退、群聊/私聊展示名与成功文案键） |
| `dynamic/components/DynamicSidebar.kt` | `Features/Dynamic/DynamicSidebarPolicy.swift` | 动态侧栏（收起时长 80dp 基准 + 40ms/100dp 上限 480ms×sqrt、壁纸透明度 0.74/0.80） |
| `dynamic/components/DynamicSubReplyPreviewHost.kt` | `Features/Dynamic/DynamicSubReplyPreviewHostPolicy.swift` | 动态楼中楼预览宿主（置顶回复、当前账号可删、被覆盖模糊进度透传） |
| `dynamic/components/DynamicTimePolicy.kt` | `Features/Dynamic/DynamicTimePolicy.swift` | 优先使用发布秒级时间戳格式化为刚刚/分钟/小时/天前，缺失时回退原始文本；已接入 DynamicScreen 作者时间显示 |
| `dynamic/components/DynamicTopBar.kt` | `Features/Dynamic/DynamicTopBarPolicy.swift` | 动态页显示模式（5 种布局、横排/固定侧栏/右对齐/抽屉判定与中文标签） |
| `dynamic/components/DynamicTranslationPolicy.kt` | `Features/Dynamic/DynamicTranslationPolicy.swift` | 动态正文翻译入口判定与系统翻译链接打开 |
| `dynamic/components/DynamicUpUpdateWindowSheet.kt` | `Features/Dynamic/DynamicUpUpdateWindowSheetPolicy.swift` | UP 主更新窗口弹层（初始预设 LAST_24_HOURS、扫描页数与取消门控、分组与成员加载拦截、摘要与时间戳格式化、状态页签与内容范围键） |
| `dynamic/components/DynamicUserAvatarRequest.kt` | `Features/Dynamic/DynamicUserAvatarRequestPolicy.swift` | 动态头像解码尺寸钳制（48–256px）、精确裁剪与关闭淡入 |
| `dynamic/components/DynamicUserLiveBadge.kt` | `Features/Dynamic/DynamicUserLiveBadgePolicy.swift` | 动态作者直播中徽标（脉搏圆点动画、直播中标签、最小高度、无直播不渲染） |
| `dynamic/components/DynamicVoteDialog.kt` | `Features/Dynamic/DynamicVoteDialogPolicy.swift` | 动态投票弹窗（单选/多选选项、选中集合、提交禁用、提交中与错误提示） |
| `dynamic/components/ForwardedContent.kt` | `Features/Dynamic/ForwardedContentPolicy.swift` | 转发内容图片预览（取图列表、索引越界或空列表不打开、初始索引直传） |
| `dynamic/components/ImagePreviewDecodePolicy.kt` | `Features/Dynamic/ImagePreviewDecodePolicy.swift` | 预览/评论/九宫格/原图解码像素上限与 ARGB8888 字节估算 |
| `dynamic/components/ImagePreviewDialog.kt` | `Features/Dynamic/ImagePreviewDialogPolicy.swift` | 图片预览（5 标签、24h 缓存、URL 规范化与 MIME、实况四级匹配、8px 外扩隐藏与 Pager 键） |
| `dynamic/components/ImagePreviewFeedbackPolicy.kt` | `Features/Dynamic/ImagePreviewFeedbackPolicy.swift` | 图片预览保存开始/成功/失败触感等级 |
| `dynamic/components/ImagePreviewPageMotion.kt` | `Features/Dynamic/ImagePreviewPageMotionPolicy.swift` | 图片预览翻页缩放（最大 +0.1、随下拉距离线性衰减、视口半高为拖拽范围） |
| `dynamic/components/ImagePreviewPlaceholder.kt` | `Features/Dynamic/ImagePreviewPlaceholderPolicy.swift` | 预览占位图缓存键候选：来源宽度桶优先、无尺寸键、其余宽度桶按高到低回退 |
| `dynamic/components/ImagePreviewSourceAnchor.kt` | `Features/Dynamic/ImagePreviewSourceAnchorPolicy.swift` | 图片预览落位锚点（窗口矩形、真实圆角、同组图库矩形与稳定身份键） |
| `dynamic/components/ImagePreviewThumbnailScrubber.kt` | `Features/Dynamic/ImagePreviewThumbnailScrubberPolicy.swift` | 图片预览缩略图拖动条（当前索引随机拖动、选中描边、触感与自动滚动定位） |
| `dynamic/components/ImagePreviewTransitionPolicy.kt` | `Features/Dynamic/ImagePreviewTransitionPolicy.swift` | 图片预览转场（260/180ms 时长、0.96 起始缩放、18% 竖滑、1250px/s 快挥与 ±3000 钳制） |
| `dynamic/components/ImageRegionPolicy.kt` | `Features/Dynamic/ImageRegionPolicy.swift` | 图片预览按视口区域解码、网格合并与单块最长边 2048 限制 |
| `dynamic/components/ImageSaveLocationPolicy.kt` | `Features/Dynamic/ImageSaveLocationPolicy.swift` | 图片保存目标判定（SAF 树 URI/MediaStore）与默认相册相对路径 |
| `dynamic/components/LiveCard.kt` | `Features/Dynamic/LiveCardPolicy.swift` | 动态直播卡（房间标题/UP 名/封面/分区/人气与开播徽标，点击进入直播间） |
| `dynamic/components/LivePhotoPlayback.kt` | `Features/Dynamic/LivePhotoPlaybackPolicy.swift` | 动态实况照片播放（点击切换、循环、生命周期暂停、错误恢复与封面占位） |
| `dynamic/components/OriginalImageFile.kt` | `Features/Dynamic/OriginalImageFilePolicy.swift` | 原图字节先落盘再预览/分区解码/保存（复用磁盘缓存快照、临时文件结束或取消时删除） |
| `dynamic/components/OriginalImageRegion.kt` | `Features/Dynamic/OriginalImageRegionPolicy.swift` | 原图分区解码（按视口取瓦片、2048px 上限、EXIF 旋转归一、生命周期恢复才解码） |
| `dynamic/components/RepostDialog.kt` | `Features/Dynamic/RepostDialogPolicy.swift` | 转发弹层（2000 字上限、0.85 屏高、发布中禁关闭/勾选、@ 追加长度校验、话题需文中含 #名称# 与失败恢复） |
| `dynamic/components/UltraHdrPreviewPolicy.kt` | `Features/Dynamic/UltraHdrPreviewPolicy.swift` | Ultra HDR 预览弹窗颜色模式与 Gainmap 门槛 |
| `dynamic/components/VideoCards.kt` | `Features/Dynamic/VideoCardsPolicy.swift` | 动态视频卡（封面 URL 四种规范化分支、Referer 与两尺寸卡片） |
| `dynamic/components/ZoomableImage.kt` | `Features/Dynamic/ZoomableImagePolicy.swift` | 可缩放图片（18% 越界橡皮筋、双击拖动 exp 缩放 ±2.5、边缘 ±1 翻页交接与旋转适配缩放） |
| `dynamic/components/ZoomableImageGesturePolicy.kt` | `Features/Dynamic/ZoomableImageGesturePolicy.swift` | 图片预览单指手势按轴锁定水平分页/垂直退出/图片交互 |
| `dynamic/components/ZoomableImageMotionPolicy.kt` | `Features/Dynamic/ZoomableImageMotionPolicy.swift` | 缩放图片平移边界、位置钳制与边缘甩动速度阈值/上限 |
| `dynamic/components/ZoomableImageScalePolicy.kt` | `Features/Dynamic/ZoomableImageScalePolicy.swift` | 缩放图片显示矩形、极限长宽比倍率上限与极端比例判定 |
| `dynamic/model/LiveContentModels.kt` | `Features/Dynamic/LiveContentModels.swift` | 动态直播内容 JSON 模型（LiveContentInfo/LivePlayInfo/WatchedShow） |
| `dynamic/notification/LiveReserveReminderScheduler.kt` | `Features/Dynamic/LiveReserveReminderPolicy.swift` | 预约开播提醒（提前 10 分钟调度、无效/过期取消、唯一任务覆盖） |
| `dynamic/notification/LiveReserveReminderWorker.kt` | `Features/Dynamic/LiveReserveReminderWorkerPolicy.swift` | 直播预约提醒后台任务（输入校验失败；到时发通知带预约路由；已开播/过期不发） |
| `dynamic/visibility/DynamicVisibilityCheck.kt` | `Features/Dynamic/DynamicVisibilityPolicy.swift` | 动态可见性状态判定、发布后检查门控与账号隔离反馈通知队列 |
| `dynamic/visibility/DynamicVisibilityNoticeHost.kt` | `Features/Dynamic/DynamicVisibilityNoticeHostPolicy.swift` | 发布结果提示仅展示当前账号、前台 RESUMED 第一条通知，手动检查允许点外关闭 |
| `following/FanManagementViewModel.kt` | `Features/Profile/FanManagementStatePolicy.swift` | 粉丝管理状态（当前账号身份、是否粉丝、移除中）与加载/移除门控 |
| `following/FansListScreen.kt` | `Features/Following/FansListScreenPolicy.swift` | 粉丝列表页（ViewModel key fans_{mid}、身份不匹配回退 loading、首载/刷新/加载更多/移除映射） |
| `following/FansListViewModel.kt` | `Features/Following/FansListStatePolicy.swift` | 粉丝列表状态（账号隔离、分页加载与更多、错误、总数、移除后计数与列表同步） |
| `following/FollowGroupOrderDialog.kt` | `Features/Following/FollowGroupOrderDialogSpecPolicy.swift` | 关注分组排序弹窗（VM 键与身份门控、保存完成回传、列表高 clamp(h-260,64,420)、上下移门控、拖动位移与 4dp 阴影、空态与忙碌门控） |
| `following/FollowGroupOrderPolicy.kt` | `Features/Following/FollowGroupOrderPolicy.swift` | 自定义关注分组移动、按顺序重排与保存替换 |
| `following/FollowGroupOrderViewModel.kt` | `Features/Following/FollowGroupOrderViewModelPolicy.swift` | 关注分组排序（dirty 比较、加载/移动/保存门控、成功同步草稿与失败保留排序回退文案） |
| `following/FollowingGroupPolicy.kt` | `Features/Following/FollowingGroupPolicy.swift` | 关注列表去重合并、分页继续条件、批次发布与缓存页复用校验 |
| `following/FollowingLayoutPolicy.kt` | `Features/Following/FollowingLayoutPolicy.swift` | 关注列表最大宽度 720 与批量分组弹窗最大高度 320 |
| `following/FollowingListScreen.kt` | `Features/Following/FollowingListScreenPolicy.swift` | 关注列表（全选切换、批量取关文案、跳过重载、可重试错误词、分组初选与 50/320ms/3/900ms 常量） |
| `following/FollowingUserPresentationPolicy.kt` | `Features/Following/FollowingUserPresentationPolicy.swift` | 关注时间标签与认证徽章展示 |
| `following/RemoveFanConfirmDialog.kt` | `Features/Profile/RemoveFanConfirmDialogPolicy.swift` | 移除粉丝确认弹窗标题/正文（空名回退“该用户”）与确认/取消按钮文案 |
| `home/FeedGridColumnPreference.kt` | `Features/Home/FeedGridColumnPreferencePolicy.swift` | 首页网格列数偏好（自定义开关生效、紧凑/宽竖屏/宽横屏作用域判定、按作用域给列数） |
| `home/HomeAlignedVideoRow.kt` | `Features/Home/HomeAlignedVideoRowPolicy.swift` | 首页对齐视频行（等高才测量固有尺寸；槽宽按列数/条目数分配，余数从前往后 +1px） |
| `home/HomeAvatarActionPolicy.kt` | `Features/Home/HomeAvatarActionPolicy.swift` | 首页头像打开抽屉/个人页/登录动作 |
| `home/HomeBatchDownload.kt` | `Features/Home/HomeBatchDownloadPolicy.swift` | 首页批量下载（选择模式、已选计数、开始下载门控、报告对话框与撤销提示、返回退出选择） |
| `home/HomeCardEnterAnimationPolicy.kt` | `Features/Home/HomeCardEnterAnimationPolicy.swift` | 卡片挂载进场动画门控与共享过渡协同 |
| `home/HomeCardReturnFlags.kt` | `Features/Home/HomeCardReturnFlagsPolicy.swift` | 仅匹配来源的卡片参与封面与文字交接，整页返回许可不作为每卡视觉参数 |
| `home/HomeCategoryContentState.kt` | `Features/Home/HomeCategoryContentState.swift` | 首页分类/热门子分类内容缓存、镜像同步与当前内容投影 |
| `home/HomeCategoryPage.kt` | `Features/Home/HomeCategoryPagePolicy.swift` | 首页分类页（网格/防重键、Java 标题哈希、对齐行切分、懒加载映射、预加载 4 项与游客横幅门控） |
| `home/HomeCategoryPager.kt` | `Features/Home/HomeCategoryPagerPolicy.swift` | 首页分类 Pager 原生手势时 touchSlop 乘以水平锁定系数，按页 key 隔离状态 |
| `home/HomeComponents.kt` | `Features/Home/HomeComponentsPolicy.swift` | 首页通用弹窗与错误态（欢迎弹窗打开 GitHub、错误提示 + 重试、分段选项映射） |
| `home/HomeContentFilterProjection.kt` | `Features/Home/HomeContentFilterProjection.swift` | 首页分类内容过滤、移除计数与指纹通知门控 |
| `home/HomeCoverPrefetchLedger.kt` | `Features/Home/HomeCoverPrefetchLedger.swift` | 容量 256 的封面预取 LRU 记录，命中刷新访问顺序 |
| `home/HomeCoverPreloadDeviceProfile.kt` | `Features/Home/HomeCoverPreloadDeviceProfilePolicy.swift` | 首页封面预取设备/网络画像与远场预取门控 |
| `home/HomeCoverPreloadScheduler.kt` | `Features/Home/HomeCoverPreloadScheduler.swift` | 近/远车道独立推进、窗口变化不取消在途请求与按方向排序的预取索引 |
| `home/HomeCoverPreloadWindowPolicy.kt` | `Features/Home/HomeCoverPreloadWindowPolicy.swift` | 封面预取近/远场窗口、滚动速度分级与解码字节预算 |
| `home/HomeCoverRequestPolicy.kt` | `Features/Home/HomeCoverRequestPolicy.swift` | 4:3 官方封面优先、32px 桶宽请求规格/缓存键与图片 URL 规格 |
| `home/HomeDockBackdropReusePolicy.kt` | `Features/Home/HomeDockBackdropReusePolicy.swift` | 首页背景/导航 Dock 复用 Haze 的纯布尔协调规则 |
| `home/HomeDrawerGesturePolicy.kt` | `Features/Home/HomeDrawerGesturePolicy.swift` | 抽屉打开状态手势启用与首分页右滑打开抽屉条件 |
| `home/HomeDrawerLogoutPolicy.kt` | `Features/Home/HomeDrawerLogoutPolicy.swift` | 退出回调缺失时回退个人页点击 |
| `home/HomeEmbeddedPageLayout.kt` | `Features/Home/HomeEmbeddedPageLayoutPolicy.swift` | 嵌入页顶部内边距按折叠偏移与最小状态栏高度计算，在独立重启作用域读取 |
| `home/HomeFeedCardDensityPolicy.kt` | `Features/Home/HomeFeedCardDensityPolicy.swift` | 首页卡片信息密度：官方样式或大屏多列时压缩元数据 |
| `home/HomeFeedCardStylePolicy.kt` | `Features/Home/HomeFeedCardStylePolicy.swift` | 首页卡片样式、封面比例、横排单列与布局参数 |
| `home/HomeFeedContentProcessor.kt` | `Features/Home/HomeFeedContentProcessorPolicy.swift` | 首页 feed 内容处理（按 bvid 去重、加载更多/增量刷新过滤已有项、增量刷新裁成偶数条） |
| `home/HomeFeedCoverPreload.kt` | `Features/Home/HomeFeedCoverPreloadPolicy.swift` | 首页封面预加载（仅活跃页面预取后续项、高优先级动作锁定、预取数量与离开取消） |
| `home/HomeFeedGrid.kt` | `Features/Home/HomeFeedGridSpecPolicy.swift` | 首页网格契约（常规/瀑布共享 header 跨列与 key、fullLine/items、视频卡修饰默认值与 240ms 溶散/tween 放置） |
| `home/HomeFeedGridPolicy.kt` | `Features/Home/HomeFeedGridPolicy.swift` | 首页网格列数/宽屏分档/固定列记忆与卡片比例 |
| `home/HomeFeedGridState.kt` | `Features/Home/HomeFeedGridStatePolicy.swift` | 首页网格状态（常规/瀑布双视口、home_video_ 首项 key、锚点 -y/density、顶部剩余滚动、可见项映射与布局分发） |
| `home/HomeFeedMergePolicy.kt` | `Features/Home/HomeFeedMergePolicy.swift` | 多源推荐流轮询交错合并、按 bvid/aid/owner 等身份去重与头像补全 |
| `home/HomeFeedNavigationCallbacks.kt` | `Features/Home/HomeFeedNavigationCallbacks.swift` | 首页视频/UP 主/直播点击回调容器 |
| `home/HomeFeedPinchZoomPolicy.kt` | `Features/Home/HomeFeedPinchZoomPolicy.swift` | 首页双指缩放（1.25/0.80 换档、0.05 激活、预热模糊 3.5dp、跨档 14/11dp 交接、列数边界与橡皮筋阻尼） |
| `home/HomeFeedPullToRefreshBox.kt` | `Features/Home/HomeFeedPullToRefreshPolicy.swift` | 顶部间距只在刷新容器重启作用域读取；指示器与 Miuix 容器共用间距，列表内容稳定插槽 |
| `home/HomeFeedRequestCoordinator.kt` | `Features/Home/HomeFeedRequestCoordinator.swift` | 主线程首页请求所有权、同目标串行与取消清理协调 |
| `home/HomeFeedReturnEffects.kt` | `Features/Home/HomeFeedReturnEffectsPolicy.swift` | 首页 feed 返回效果（离开顶层冻结锚点且不覆盖已同步快照；返回后重新对齐 Pager 与锚点） |
| `home/HomeFeedSkeletonCard.kt` | `Features/Home/HomeFeedSkeletonCardPolicy.swift` | 首页骨架卡（封面比例、2 行标题、横滑与故事样式、信息面着色容器与扫光降级） |
| `home/HomeFeedSkeletonVisualSpec.kt` | `Features/Home/HomeFeedSkeletonVisualSpec.swift` | 首页初始骨架在非热门/直播且无数据无错误时显示 |
| `home/HomeFeedStateCollection.kt` | `Features/Home/HomeFeedStateCollectionPolicy.swift` | 导航转场期间冻结首页显示状态；恢复收集最新值不重放中间页；不同源从各自缓存开始 |
| `home/HomeFeedVideoSource.kt` | `Features/Home/HomeFeedVideoSource.swift` | 推荐刷新索引、首页分类信息流类型、flush 场景与分页大小 |
| `home/HomeFollowFeedMappingPolicy.kt` | `Features/Home/HomeFollowFeedMappingPolicy.swift` | 关注流动态转视频 aid 回退与 bvid 非空纳入条件 |
| `home/HomeFollowFeedProcessor.kt` | `Features/Home/HomeFollowFeedProcessor.swift` | 关注动态转视频卡、时长/统计文本解析与增量刷新合并 |
| `home/HomeFollowFeedSource.kt` | `Features/Home/HomeFollowFeedPolicy.swift` | 关注视频流基线探测、增量/整页请求决策与探测到新内容后的整页替换 |
| `home/HomeFourByThreeCoverLookup.kt` | `Features/Home/HomeFourByThreeCoverLookup.swift` | 4:3 档按需取官方 cover43 的状态/占位/预取与个人卡封面 |
| `home/HomeGlassVisualPolicy.kt` | `Features/Home/HomeWallpaperZonePolicy.swift` | 全局壁纸路由域（main_host 回退 tab、路由分类集合、三档渲染范围、动态壁纸低预算半衰下限 10dp） |
| `home/HomeHeaderReturn.kt` | `Features/Home/HomeHeaderReturn.swift` | 首页顶部控件返回落位阶段更新（取消不回退为已返回）与单次消费 |
| `home/HomeHeaderScrollConnection.kt` | `Features/Home/HomeHeaderScrollConnectionPolicy.swift` | 首页头图滚动连接（下拉预滚动消费、头图折叠、底栏隐藏类型、列表索引联动与到顶显现） |
| `home/HomeHeaderScrollState.kt` | `Features/Home/HomeHeaderScrollState.swift` | 首页顶栏偏移/折叠状态所有者、回顶锁与回顶跟手揭示进度 |
| `home/HomeHeroCarouselDrawerGesture.kt` | `Features/Home/HomeHeroCarouselDrawerGesturePolicy.swift` | 首页头图轮播抽屉手势（RTL 反向、开启距离 touchSlop + 16dp、主 pass 首 down 检测） |
| `home/HomeHeroCarouselPolicy.kt` | `Features/Home/HomeHeroCarouselPolicy.swift` | 首页 Hero 轮播数量/宽高比例/布局/卡片变换与预览透明度 |
| `home/HomeImageWorkBudget.kt` | `Features/Home/HomeImageWorkBudget.swift` | 首页卡片辅助工作静默窗口（180ms）与辅助工作允许判定 |
| `home/HomeLiveTabRoutingPolicy.kt` | `Features/Home/HomeLiveTabRoutingPolicy.swift` | 首页顶栏直播/追番嵌入页、返回目标页与滚动目标解析 |
| `home/HomeMemoryRecovery.kt` | `Features/Home/HomeMemoryRecovery.swift` | 首页内存恢复快照模型、支持分类、锚点索引与版式变化后的偏移恢复 |
| `home/HomeNativePagerDrawerGesture.kt` | `Features/Home/HomeNativePagerDrawerGesturePolicy.swift` | 首页原生分页抽屉手势（垂直优先、横向锁定斜率、最小抛掷速度、RTL 反向与释放判定） |
| `home/HomeNotInterestedPolicy.kt` | `Features/Home/HomeNotInterestedPolicy.swift` | 不感兴趣动作/撤销恢复/反馈关键词提取与本地过滤 |
| `home/HomeOverlayMotionPolicy.kt` | `Features/Home/HomeOverlayMotionPolicy.swift` | 首页刷新提示/撤销按钮/预览浮层/侧边导航动效时长规格 |
| `home/HomePagerCoordinator.kt` | `Features/Home/HomePagerCoordinatorPolicy.swift` | 首页 Tab 程序切页协调（点击同步占有切页状态、统计在途切页、保留标签身份与对齐状态） |
| `home/HomePagerPageWork.kt` | `Features/Home/HomePagerPageWork.swift` | 首页 Pager 页面可见/收集更新/附加工作权限判定 |
| `home/HomePagerSyncEffects.kt` | `Features/Home/HomePagerSyncEffectsPolicy.swift` | 首页 Pager 同步（300ms 清切换标记、顶层活跃+已对齐反向同步、静止非切换回写、SWITCH_CATEGORY 与隐藏分类回退） |
| `home/HomePerformancePolicy.kt` | `Features/Home/HomePerformancePolicy.swift` | 首页材质/动效/省流量与预取前置配置 |
| `home/HomePublishTimePrefetch.kt` | `Features/Home/HomePublishTimePrefetchLogicPolicy.swift` | 发布时间预取（150ms 节流、跳步=列数×2、飞速滑过清空目标与五条跳过条件） |
| `home/HomePublishTimePrefetchPolicy.kt` | `Features/Home/HomePublishTimePrefetchPolicy.swift` | 预取视口前后一行发布时间范围、账号代次键与 512 条去重记忆 |
| `home/HomePullRefreshMotion.kt` | `Features/Home/HomePullRefreshMotionPolicy.swift` | 首页下拉刷新位移（协程采样距离、图层读取位移避免逐帧重组 Pager 页面） |
| `home/HomePullRefreshUiPolicy.kt` | `Features/Home/HomePullRefreshUiPolicy.swift` | 下拉刷新距离/提示/指示器位置/内容偏移与截图样式动效参数 |
| `home/HomeRecommendDedupeStore.kt` | `Features/Home/HomeRecommendDedupeEngine.swift` | 按统一 av 号计数与冷却的推荐去重引擎、回填与次数角标 |
| `home/HomeRefreshFeedbackHost.kt` | `Features/Home/HomeRefreshFeedbackHostPolicy.swift` | 首页刷新反馈宿主（成功/失败重试/撤销/阻塞时长策略与独立作用域隔离） |
| `home/HomeRefreshOverlays.kt` | `Features/Home/HomeRefreshOverlaysPolicy.swift` | 首页刷新浮层（刷新中/错误提示条、横向拖动关闭、层级与自动隐藏时长） |
| `home/HomeRefreshUiPolicy.kt` | `Features/Home/HomeRefreshUiPolicy.swift` | 首页刷新事件/分页翻页/基线新增/旧内容分隔与后台自动刷新门控 |
| `home/HomeReturnAnimationPolicy.kt` | `Features/Home/HomeReturnAnimationPolicy.swift` | 返回动画抑制时长：转场时长+buffer+平板额外 buffer 或 220/240ms |
| `home/HomeReturnState.kt` | `Features/Home/HomeReturnState.swift` | 首页锚点冻结/消费、视频导航代次、可见性变化与返回保护窗 |
| `home/HomeScreen.kt` | `Features/Home/HomeScreenPolicy.swift` | 首页（滚动请求枚举、壁纸作用域与就绪判定、顶栏度量与滚动渐变 alpha、网格键、前台自动刷新门控、旧内容揭示、首卡绘制通知、抽屉返回关闭、dock feed 键、撤销刷新门控） |
| `home/HomeScrollOffsetPolicy.kt` | `Features/Home/HomeScrollOffsetPolicy.swift` | 累计首页全局滚动偏移并忽略小于 0.5px 增量 |
| `home/HomeScrollRequestPolicy.kt` | `Features/Home/HomeScrollRequestPolicy.swift` | 回顶请求归属当前顶栏页/热门子分类/导航代次且非滚动中才生效 |
| `home/HomeSleepReminderMotion.kt` | `Features/Home/HomeSleepReminderMotionPolicy.swift` | 首页睡眠提醒动效（纵向拖动关闭阈值与速度判定、回弹、降低动效与自动收起） |
| `home/HomeSleepReminderOverlay.kt` | `Features/Home/HomeSleepReminderOverlayPolicy.swift` | 深夜睡眠提醒宿主（显示与设置弹窗门控、460dp 最大宽、减动效淡入淡出替代滑入滑出、玻璃/水波/普通三种底色、0.8 屏高弹窗与关闭持久化） |
| `home/HomeSleepReminderPolicy.kt` | `Features/Home/HomeSleepReminderPolicy.swift` | 睡眠提醒窗口/夜次、剩余比例、预设时间与格式化 |
| `home/HomeStartupFeedStore.kt` | `Features/Home/HomeStartupFeedStore.swift` | 最近一次推荐首屏快照 JSON 持久化（12 卡/24 小时 TTL） |
| `home/HomeStateProjection.kt` | `Features/Home/HomeStateProjection.swift` | 首页字段同步只读投影与变化去重订阅 |
| `home/HomeSystemBarsPolicy.kt` | `Features/Home/HomeSystemBarsPolicy.swift` | 首页顶层系统栏接管与状态栏深色图标（采样亮度/前景亮度/皮肤颜色模式/强制色调）判定 |
| `home/HomeTodayWatchHost.kt` | `Features/Home/HomeTodayWatchHostPolicy.swift` | 今日推荐内容宿主（仅推荐分类订阅；非推荐页返回默认态；不允许更新时只读快照） |
| `home/HomeTopCategoryPolicy.kt` | `Features/Home/HomeTopCategoryPolicy.swift` | 首页顶栏标签数量上限/默认与自定义排序/订阅入口与键/文案 |
| `home/HomeTopContentSpacingPolicy.kt` | `Features/Home/HomeTopContentSpacingPolicy.swift` | 顶部搜索行高度/标签间距、滚动距离与 MD3 非玻璃 12dp 收紧量 |
| `home/HomeTopTabGesturePolicy.kt` | `Features/Home/HomeTopTabGesturePolicy.swift` | 顶部标签拖拽折叠/展开阈值、自动折叠状态与折叠手柄高度 |
| `home/HomeTopTabRevealPolicy.kt` | `Features/Home/HomeTopTabRevealPolicy.swift` | 首页隐藏顶部分类时有效高度与统一面板/非统一面板顶栏高度计算 |
| `home/HomeUiState.kt` | `Features/Home/HomeUiStateModels.swift` | 用户状态、直播子分类、今日推荐卡片配置与分类标签辅助 |
| `home/HomeUnreadBadgeUpdates.kt` | `Features/Home/HomeUnreadBadgeUpdates.swift` | 首页消息未读角标显示模式（隐藏/圆点/数字）与显示值解析 |
| `home/HomeUpAvatarCacheStore.kt` | `Features/Home/HomeUpAvatarCacheStore.swift` | 首页 UP 主头像 URL 文件缓存（最多 320 条/7 天 TTL） |
| `home/HomeVideoClickRequest.kt` | `Features/Home/HomeVideoClickRequest.swift` | 首页视频点击请求模型、分类路由与竖屏缓存回退 |
| `home/HomeVideoPreviewHost.kt` | `Features/Home/HomeVideoPreviewHostPolicy.swift` | 首页视频预览宿主（预览/分享/封面保存动作留在独立宿主，导航只上交点击回调；屏蔽作者确认） |
| `home/HomeVideoReturnEffects.kt` | `Features/Home/HomeVideoReturnEffectsPolicy.swift` | 首页视频返回效果（源可见判定；卡片进场保护窗与结束通知；快速返回不重复播放） |
| `home/HomeViewModel.kt` | `Features/Home/HomeViewModelPolicy.swift` | 首页 ViewModel（撤销与预热超时 5000ms、BV 前缀启动候选、列表上限 500、今日观看 RELAX/LEARN 三向映射与运行时配置字段、后台裁剪非活跃分类、文案回退） |
| `home/HomeVisibleItemKeyCache.kt` | `Features/Home/HomeVisibleItemKeyCache.swift` | 可见项 key 集合未变化时复用旧集合 |
| `home/HomeVisualPalette.kt` | `Features/Home/HomeVisualPalette.swift` | 首页玻璃光谱/竖屏强调色/深浅色底栏与搜索框配色 |
| `home/HomeWallpaperBackdrop.kt` | `Features/Home/HomeWallpaperBackdropPolicy.swift` | 首页壁纸背板（壁纸 URI、全局背板可见、加载状态与变换范围钳制） |
| `home/HomeWatchLaterPolicy.kt` | `Features/Home/HomeWatchLaterPolicy.swift` | 稍后再看 aid 有效则用 aid 否则回退 id |
| `home/HomeWaterfallMotionSpec.kt` | `Features/Home/HomeWaterfallMotionSpec.swift` | 瀑布流淡入/展开/淡出与横幅入场时长参数 |
| `home/PopularFeedPolicy.kt` | `Features/Home/PopularFeedPolicy.swift` | 热门综合分区支持加载更多与每周必看取最大期数 |
| `home/RecommendationBlockEditor.kt` | `Features/Home/RecommendationBlockEditorPolicy.swift` | 推荐屏蔽编辑器（标题/UP 预填清洗、按行去空配词集合与撤销/失败提示） |
| `home/TodayWatchCandidatePoolPolicy.kt` | `Features/Home/TodayWatchCandidatePoolPolicy.swift` | 候选池签名、本地+扩展候选合并去重与 10 分钟缓存复用/代次校验 |
| `home/TodayWatchHistorySource.kt` | `Features/Home/TodayWatchHistorySource.swift` | 单账号历史采样缓存（10 分钟 TTL、最多 3 页/20-120 条） |
| `home/TodayWatchMotionPolicy.kt` | `Features/Home/TodayWatchMotionPolicy.swift` | 今日必看瀑布流非线性延迟（基准/指数/上限钳制） |
| `home/TodayWatchPolicy.kt` | `Features/Home/TodayWatchPolicy.swift` | 今日推荐时长筛选、时长估算/标题、创作者/惩罚信号与对数饱和归一化 |
| `home/TodayWatchQueuePolicy.kt` | `Features/Home/TodayWatchQueuePolicy.swift` | 从今日推荐单消费视频、清理解释/评分/置信度并在低于预览上限时补货 |
| `home/TodayWatchRecommendationBuilder.kt` | `Features/Home/TodayWatchRecommendationBuilder.swift` | 推荐插件结果到今日推荐计划（模式/UP 排行/队列/解释/分数/置信度）映射 |
| `home/TodayWatchRefreshPolicy.kt` | `Features/Home/TodayWatchRefreshPolicy.swift` | 今日推荐单自动重建条件与手动刷新收集已消费 bvid |
| `home/TodayWatchStartupRevealPolicy.kt` | `Features/Home/TodayWatchStartupRevealPolicy.swift` | 冷启动 20s 窗口内今日推荐单自动曝光等待/曝光/跳过判定 |
| `home/TodayWatchTasteSheet.kt` | `Features/Home/TodayWatchTasteSheetPolicy.swift` | 今日推荐兴趣画像弹窗（常看 UP 计数、减少 UP/不感兴趣/屏蔽词三类撤销清理） |
| `home/WeeklySeriesScreen.kt` | `Features/Home/WeeklySeriesScreenPolicy.swift` | 每周必看页（期号文案切换与按钮门控、滚回顶部、内容宽与列数、卡片宽公式下限 120dp、行对齐、模糊/渐进/淡出三开关与卡片关闭动效玻璃） |
| `home/WeeklySeriesViewModel.kt` | `Features/Home/WeeklySeriesViewModelPolicy.swift` | 每周必看（9 字段状态、初始期号回退最大号、weeklyNumber 键、加载重置与三类失败文案/过滤） |
| `home/components/BottomBar.kt` | `Features/Home/BottomBarPolicy.swift` | 底栏（13 导航项与别名查找键、MD3 浮动 chrome、浮宽/槽宽/中心 X、搜索布局与 52dp/96ms/-1 常量） |
| `home/components/BottomBarChromeMotionSpec.kt` | `Features/Home/BottomBarChromeMotionSpec.swift` | 底栏形变/内容/点击脉冲/搜索保持动效时长与弹簧参数 |
| `home/components/BottomBarFloatingSegmentedControl.kt` | `Features/Home/BottomBarFloatingSegmentedControlPolicy.swift` | 底栏悬浮分段控件（选中索引钳制与指示器中心比例） |
| `home/components/BottomBarGlassMaterialPolicy.kt` | `Features/Home/BottomBarGlassMaterialPolicy.swift` | 底栏玻璃材质规格/容器透明度/滚动时长与液态玻璃着色器 uniform |
| `home/components/BottomBarLiquidSegmentedControl.kt` | `Features/Home/BottomBarLiquidSegmentedControlPolicy.swift` | 底栏液态分段控件（58dp 高、1.6..3.2 指示器比、4dp 内缩、禁用 0.42 透明度与拖动/扫过判定） |
| `home/components/BottomBarLiveIcons.kt` | `Features/Home/BottomBarLiveIconPolicy.swift` | 直播信号波纹底栏图标几何参数（24dp 网格、中心圆点 + 双层信号弧） |
| `home/components/BottomBarMatchedLiquidChrome.kt` | `Features/Home/BottomBarMatchedLiquidChromePolicy.swift` | 底栏匹配液态玻璃（横/纵向判定、TOP/BOTTOM 捕获边与 BILIPAI_TUNED 默认配置） |
| `home/components/BottomBarSearchContentLayout.kt` | `Features/Home/BottomBarSearchContentLayout.swift` | 底栏搜索图标到输入框前缘随进度连续插值的内边距计算 |
| `home/components/BottomBarSearchLayoutState.kt` | `Features/Home/BottomBarSearchLayoutStatePolicy.swift` | 底栏搜索布局几何（停靠区/搜索宽高与间距、最小指示器宽、启动调整间距与动效降级） |
| `home/components/BottomBarSuggestionPolicy.kt` | `Features/Home/BottomBarSuggestionPolicy.swift` | 底栏联想数据源决策与配置模型 |
| `home/components/BottomBarTypographySpec.kt` | `Features/Home/BottomBarTypographySpec.swift` | Dock 标签字号/行高按 fontScale 封顶（1.15x 反比抵消） |
| `home/components/BottomBarUiSkin.kt` | `Features/Home/BottomBarUiSkinPolicy.swift` | 底栏皮肤（插画底栏需背景+图标非平板、图标 slot-8 钳制 24..52dp 与 Dock 间距 Token） |
| `home/components/DrawerMotionBudgetPolicy.kt` | `Features/Home/DrawerMotionBudgetPolicy.swift` | 抽屉过渡中降级运动预算、模糊开关与低预算强制关闭 |
| `home/components/FeedRefreshDivider.kt` | `Features/Home/FeedRefreshDividerPolicy.swift` | 首页刷新分隔条（标题 + 摘要、Miuix 卡片容器形状、其余圆角容器、老内容容器底色） |
| `home/components/FloatingBottomBar.kt` | `Features/Home/FloatingBottomBarPolicy.swift` | 悬浮底栏（0.6 弹性/0.025 拉伸/360dp 边缘滚动/56dp 高、0.05 吸附容差与跟随抑制） |
| `home/components/FloatingBottomBarGeometry.kt` | `Features/Home/FloatingBottomBarGeometryPolicy.swift` | 悬浮底栏几何（1.35 指示器比、64/24/16/10/14/8dp 规格、高亮半径与胶囊宽度 1..2dp） |
| `home/components/FloatingDockChrome.kt` | `Features/Home/FloatingDockChromePolicy.swift` | 悬浮坞装饰（指示器光学缩放钳制 0..1 与色散边缘带 22%×进展、gapOnly/横向返回规则） |
| `home/components/GlassDockMotion.kt` | `Features/Home/GlassDockMotion.swift` | 玻璃底栏形变弹簧（标准/弹性）与联动底栏展开方向判定 |
| `home/components/GlassGravitySensor.kt` | `Features/Home/GlassGravitySensorPolicy.swift` | 玻璃重力高光方位量化（3° 一档 120 档、投影不足回退正上方、共享订阅引用计数） |
| `home/components/HomeHeader.kt` | `Features/Home/HomeHeaderPolicy.swift` | 首页头部（0.10 玻璃 alpha、材质/渲染/表面决策、搜索位移、折叠布局与未读描述） |
| `home/components/HomeHeroCarousel.kt` | `Features/Home/HomeHeroCarouselSpecPolicy.swift` | 首页主视觉轮播（共享元素转场锚点、弹簧按压反馈 0.97、横向 Pager 与指示点 8/6dp、自动播放 5000ms 暂停条件、封面解码与 crossfade 关闭、轮播循环与键盘/点击组合） |
| `home/components/HomeHeroCarouselImmersive.kt` | `Features/Home/HomeHeroCarouselImmersivePolicy.swift` | 首页头图轮播沉浸模式（自动播放间隔、拖动暂停、指示器、页数与宽高比例） |
| `home/components/HomeInteractionMotionBudgetPolicy.kt` | `Features/Home/HomeInteractionMotionBudgetPolicy.swift` | 交互动效预算、顶栏视口同步、指示条位置与弹性下划线 |
| `home/components/HomeNavigationIconPolicy.kt` | `Features/Home/HomeNavigationIconPolicy.swift` | 首页底栏/侧栏/顶部分区导航图标角色、来源与资源名解析 |
| `home/components/HomeNotInterestedReasonSheet.kt` | `Features/Home/HomeNotInterestedReasonSheetPolicy.swift` | 首页不感兴趣原因面板（原因列表、选择后提交反馈并关闭、反馈类型判定、导航栏内边距） |
| `home/components/HomeOverlayPillButton.kt` | `Features/Home/HomeOverlayPillButtonPolicy.swift` | 首页浮层胶囊玻璃门控（系统版本 + 低模糊预算降级；backdrop 只接独立录制层防自采样） |
| `home/components/HomeRefreshIndicator.kt` | `Features/Home/HomeRefreshIndicatorPolicy.swift` | 首页刷新指示器（下拉进度驱动缩放透明度、刷新中旋转动画、文案与动效降级） |
| `home/components/HomeRefreshMotionSpec.kt` | `Features/Home/HomeRefreshMotionSpec.swift` | MD3/iOS 下拉刷新弹簧阻尼与刚度参数 |
| `home/components/HomeSelectionIndicatorPolicy.kt` | `Features/Home/HomeSelectionIndicatorPolicy.swift` | 首页选中指示器胶囊/下划线样式选择 |
| `home/components/HomeTopControls.kt` | `Features/Home/HomeTopControlsPolicy.swift` | 首页顶栏控件（头像/搜索/扫一扫、未登录人形占位、48dp 触控与按压位移） |
| `home/components/HomeTopReadabilityProtection.kt` | `Features/Home/HomeTopReadabilityProtectionPolicy.swift` | 非玻璃首页顶栏渐进可读性遮罩（0.52/0.84/0.64，底部 S 曲线归零） |
| `home/components/HomeTopTabChrome.kt` | `Features/Home/HomeTopTabChromePolicy.swift` | 首页顶部标签栏（标签列表、选中态、指示器、角标与宽度上限、滚动与对比度） |
| `home/components/HomeTopTabFloatingDock.kt` | `Features/Home/HomeTopTabFloatingDockPolicy.swift` | 首页顶部标签悬浮坞（玻璃启用与下划线排除、折痕单侧 160dp 阈值与 MD3/Miuix 工具栏判定） |
| `home/components/HomeTopTabMotionSpec.kt` | `Features/Home/HomeTopTabMotionSpec.swift` | 首页顶部分类胶囊 260ms/原生 MD3 240ms 动效与玻璃弹簧参数 |
| `home/components/LastPositionPill.kt` | `Features/Home/LastPositionPillPolicy.swift` | 上次观看位置悬浮药丸（拖动存位置、贴边吸附、关闭隐藏、淡入缩放与位置保存） |
| `home/components/LinkedBottomDock.kt` | `Features/Home/LinkedBottomDockPolicy.swift` | 联动底栏（紧凑主页按钮、正在播放槽位与搜索胶囊三段显隐） |
| `home/components/LinkedDockBehavior.kt` | `Features/Home/LinkedDockBehaviorPolicy.swift` | 听视频小横条与底栏联动滚动累计、播放存在态动画状态与槽位保留 |
| `home/components/LinkedDockPolicy.kt` | `Features/Home/LinkedDockPolicy.swift` | 联动底栏玻璃/搜索显隐、相位状态机与几何布局 |
| `home/components/LiquidDockHapticPolicy.kt` | `Features/Home/LiquidDockHapticPolicy.swift` | Dock 拖动槽位切换触感：起点阈值、0.58 槽位滞回、50ms 冷却与跳槽不补发 |
| `home/components/LiquidGlassAdaptiveReadability.kt` | `Features/Home/LiquidGlassAdaptiveReadabilityPolicy.swift` | 液态玻璃自适应可读性（采样亮度判前景明暗、500ms 节流、窗口范围采样与颜色过渡） |
| `home/components/LiquidGlassReadabilitySampling.kt` | `Features/Home/LiquidGlassReadabilitySampling.swift` | 按绘制通知合并采样液态玻璃可读性（350ms 初始/1500ms 最小间隔） |
| `home/components/LiquidGlassSelectionContentPolicy.kt` | `Features/Home/LiquidGlassSelectionContentPolicy.swift` | 底栏液态玻璃选中内容色（可见/导出）与前景层级判定 |
| `home/components/LiquidGlassShader.kt` | `Features/Home/LiquidGlassShader.swift` | 液态玻璃边缘折射 AGSL 着色器源码与键 |
| `home/components/LiquidGlassSideBar.kt` | `Features/Home/LiquidGlassSideBarPolicy.swift` | 液态玻璃侧栏（选中索引钳制、横纵向判定与指示器中心比例） |
| `home/components/LiquidGlassTuning.kt` | `Features/Home/LiquidGlassTuningPolicy.swift` | 液态玻璃调校参数（进度强度归一、预设与可读性、旧版迁移、渐进模糊起止与曲线） |
| `home/components/LiquidIndicator.kt` | `Features/Home/LiquidIndicatorPolicy.swift` | 液态指示器（顶部宽度比例/0.72/52 与液态 1.18×/88..120、平移边界钳制、镜头折射 58+54 与色散 0.06 上限） |
| `home/components/MaterialBackdropBlur.kt` | `Features/Home/MaterialBackdropBlurPolicy.swift` | 经典磨砂固定分辨率采样（sigma=radius*0.45、padding≥3*sigma、downscale=1、noise=0） |
| `home/components/MaterialSideBar.kt` | `Features/Home/MaterialSideBarPolicy.swift` | Material 侧栏（窄栏/永久抽屉按宽度切换、选中项、工具提示、调换位置入口） |
| `home/components/Md3BottomBarFitPolicy.kt` | `Features/Home/Md3BottomBarFitPolicy.swift` | MD3 悬浮导航栏宽度不足时先收留白/选中文字，保留 48dp 按钮 |
| `home/components/MineSideDrawer.kt` | `Features/Home/MineSideDrawerSpecPolicy.swift` | 首页侧边抽屉（宽度按窗口与布局策略上限、底部占位叠加遮挡高、条目顺序与隐藏过滤、排序弹窗与保存回调、haze/miuix/液态玻璃与皮肤背景门控） |
| `home/components/MineSideDrawerLayoutPolicy.kt` | `Features/Home/MineSideDrawerLayoutPolicy.swift` | 侧边抽屉按屏幕宽度的布局参数与宽度/底部占位计算 |
| `home/components/MineSideDrawerVisualPolicy.kt` | `Features/Home/MineSideDrawerVisualPolicy.swift` | 侧边抽屉玻璃调色板与遮罩透明度 |
| `home/components/MiuixBottomBarSelection.kt` | `Features/Home/MiuixBottomBarSelectionPolicy.swift` | Miuix 底栏拖动选择（横向拖动接管、选中索引随拖动更新、松手提交与高亮移动） |
| `home/components/OfficialProgressiveTopBlur.kt` | `Features/Home/OfficialProgressiveTopBlurPolicy.swift` | 官方渐进顶部模糊（Android 31+ RuntimeShader 门槛、起止比例与曲线、低性能降级为遮罩） |
| `home/components/ProgressiveTopChrome.kt` | `Features/Home/ProgressiveTopChromePolicy.swift` | 渐进顶部浏览器条（10dp 模糊半径、低模糊预算降级、壁纸保护透明度与混色叠加） |
| `home/components/ScrollCompactNavigation.kt` | `Features/Home/ScrollCompactNavigationPolicy.swift` | 滚动紧凑导航（超阈值收起/回顶显示、位移与透明度、指针只观察不消费） |
| `home/components/SideBar.kt` | `Features/Home/SideBarPolicy.swift` | 平板侧边导航栏（点击 LIGHT 触感与 300ms 防抖、展开判定与宽度 72/200dp、水波与壁纸保护色开关、指示器位移与颜色过渡、安全区左右） |
| `home/components/SideBarMotionSpec.kt` | `Features/Home/SideBarMotionSpec.swift` | 导航图标跨选缩放/抬升/摇摆与弹簧参数 |
| `home/components/SideBarRendererPolicy.kt` | `Features/Home/SideBarRendererPolicy.swift` | 首页侧边栏渲染器决策、液态玻璃几何、选中进度与点击动作 |
| `home/components/TopBar.kt` | `Features/Home/TopBarPolicy.swift` | 首页顶栏（标签模式归一、Dock 指示器宽高/间隙、可见槽位、MD3/iOS 宽度计算与图标名映射） |
| `home/components/TopChromeColorPolicy.kt` | `Features/Home/TopChromeColorPolicy.swift` | 顶部渐隐保留背景色，45% 背景混合与 12 次二分回退保证前景文字对比度 |
| `home/components/TopTabMaterialIconPolicy.kt` | `Features/Home/TopTabMaterialIconPolicy.swift` | 顶部栏目 key/中文标签到 SF Symbol 的固定映射 |
| `home/components/TopTabStylePolicy.kt` | `Features/Home/TopTabStylePolicy.swift` | 顶部标签材质与指示器（PLAIN/BLUR/LIQUID_GLASS、重复点击滚到顶、30dp/9dp 紧凑指示器与调参默认值） |
| `home/components/VerticalPhoneDock.kt` | `Features/Home/VerticalPhoneDockPolicy.swift` | 竖屏侧栏底栏（8/52/4dp 常量、64/56dp 宽度与水平+顶部安全边保护） |
| `home/components/VideoPreviewDialog.kt` | `Features/Detail/VideoPreviewDialogPolicy.swift` | 视频长按预览弹窗（封面保存门控、屏蔽 UP mid>0 与仅本地/本地+远端两模式） |
| `home/components/VideoPreviewPeekPolicy.kt` | `Features/Home/VideoPreviewPeekPolicy.swift` | 长按预览菜单命中/松手结果/吸起变换与会话指针状态 |
| `home/components/cards/CoverCardBlur.kt` | `Features/Home/CoverCardBlurPolicy.swift` | 封面高斯模糊采样尺寸、归一化权重与 alpha 加权可分离模糊 |
| `home/components/cards/HomeCardTintTimingPolicy.kt` | `Features/Home/HomeCardTintTimingPolicy.swift` | 首页卡片跟随取色的渐入时长决策 |
| `home/components/cards/HomeCardTintWarm.kt` | `Features/Home/HomeCardTintWarmPolicy.swift` | 预取成功后取色预热 90ms 静默等待与空键/空 URL 门控 |
| `home/components/cards/HomeCoverRegistration.kt` | `Features/Home/HomeCoverRegistrationPolicy.swift` | 可见卡片封面登记与点击冻结图源继承（仅实际点击卡片来源实例可继承） |
| `home/components/cards/HomeStyleSingleColumnVideoCard.kt` | `Features/Home/HomeStyleSingleColumnVideoCardPolicy.swift` | 单列视频卡（转场默认链、紧凑分区卡片/封面圆角回退与发布时替换 UP 名条件） |
| `home/components/cards/HomeVideoGlassBadgeStylePolicy.kt` | `Features/Home/HomeVideoGlassBadgeStylePolicy.swift` | 卡片角标效果模式到玻璃/纯色视觉决策 |
| `home/components/cards/HorizontalVideoCardFrame.kt` | `Features/Home/HorizontalVideoCardFramePolicy.swift` | 横向视频卡并排几何（封面宽高、16:9、标题行数、内边距与间距、按宽度切布局） |
| `home/components/cards/HorizontalVideoCardLayoutPolicy.kt` | `Features/Home/HorizontalVideoCardLayoutPolicy.swift` | 横向视频卡封面/行高/最小高度与比例计算 |
| `home/components/cards/HorizontalVideoCardStats.kt` | `Features/Home/HorizontalVideoCardStatsPolicy.swift` | 横向视频卡数据行（播放/字幕图标、FlowRow 自适应换行、文本测量缓存按字体密度方向取键） |
| `home/components/cards/StoryVideoCard.kt` | `Features/Home/StoryVideoCardPolicy.swift` | 故事样式视频卡（24dp 圆角、16:10 封面、标题 1..2 行叠底与 20 项样式默认值） |
| `home/components/cards/VideoCard.kt` | `Features/Home/VideoCardPolicy.swift` | 首页视频卡（长按菜单、锚点偏移、封面缓存键三层、元数据透明度与 35 项样式默认） |
| `home/components/cards/VideoCardAdaptiveTintPolicy.kt` | `Features/Home/VideoCardAdaptiveTintPolicy.swift` | 封面取色区域、壁纸联动卡片着色与自适应文字颜色 |
| `home/components/cards/VideoCardCaptureState.kt` | `Features/Home/VideoCardCaptureStatePolicy.swift` | 卡片与封面绘制完成记录、点击冻结所有权与进场后像素捕获门控 |
| `home/components/cards/VideoCardCoverColorDiskCache.kt` | `Features/Home/VideoCardCoverColorDiskCache.swift` | 封面代表色 FNV-1a 哈希、BPCC v2 二进制编解码与 LRU 文件缓存 |
| `home/components/cards/VideoCardCoverColorStore.kt` | `Features/Home/VideoCardCoverColorStorePolicy.swift` | 封面代表色提取（2 路并发信号量、LRU 缓存、HCT 取色、RGB565 禁用与取消透传） |
| `home/components/cards/VideoCardCoverDurationText.kt` | `Features/Home/VideoCardCoverDurationTextPolicy.swift` | 封面时长叠字样式（白字+柔和阴影，无黑底胶囊） |
| `home/components/cards/VideoCardCoverMetadataLayout.kt` | `Features/Home/VideoCardCoverMetadataLayoutPolicy.swift` | 封面元数据布局（先测统计宽度决定单行/两行；时长靠右或下移不重叠） |
| `home/components/cards/VideoCardCoverOverlayTextPolicy.kt` | `Features/Home/VideoCardCoverOverlayTextPolicy.swift` | 封面叠字轻阴影透明度/偏移/模糊半径 |
| `home/components/cards/VideoCardCoverStatsLayoutPolicy.kt` | `Features/Home/VideoCardCoverStatsLayoutPolicy.swift` | 封面统计角标宽度估算、在线数显示门控与底部留白 |
| `home/components/cards/VideoCardDurationBadgeVisualPolicy.kt` | `Features/Home/VideoCardDurationBadgeVisualPolicy.swift` | 时长角标背景透明度/紧凑与加宽最小宽度按文本长度选择 |
| `home/components/cards/VideoCardHistoryProgressPolicy.kt` | `Features/Home/VideoCardHistoryProgressPolicy.swift` | 首页卡片历史进度状态/进度条显示与比例 |
| `home/components/cards/VideoCardMenuState.kt` | `Features/Home/VideoCardMenuState.swift` | 卡片菜单与 AI 总结弹层状态 |
| `home/components/cards/VideoCardOnlineCountStore.kt` | `Features/Home/VideoCardOnlineCountStore.swift` | 卡片在线人数缓存键/展示文本、60 秒 TTL、并发去重与容量清理 |
| `home/components/cards/VideoCardPublishTimeState.kt` | `Features/Home/VideoCardPublishTimePolicy.swift` | 缺失发布时间按需补取（150ms 延迟、2 并发、账号隔离缓存）与卡片时间回退 |
| `home/components/cards/VideoCardScrollLiteVisualPolicy.kt` | `Features/Home/VideoCardScrollLiteVisualPolicy.swift` | 滚动精简模式视觉、返回上下文判定、来源卡可见透明度与横卡 chrome 位移 |
| `home/components/cards/VideoCardShellReturnChrome.kt` | `Features/Home/VideoCardShellReturnChromePolicy.swift` | 源卡信息区返回 chrome（仅 chrome 透明度；快速返回跳过；横卡随主进度移动；绘制阶段读所有权） |
| `home/components/cards/VideoCardSourceInteraction.kt` | `Features/Home/VideoCardSourceInteraction.swift` | 卡片按压/待处理点击的瞬时输入状态与点击时间戳 |
| `home/components/cards/VideoCardVisibilityState.kt` | `Features/Home/VideoCardVisibilityState.swift` | 卡片窗口可见性与图片加载权限合并 |
| `home/components/cards/VideoPremiumBadgePolicy.kt` | `Features/Home/VideoPremiumBadgePolicy.swift` | 视频充电专属/付费角标判定 |
| `home/components/cards/VideoRecommendationBadge.kt` | `Features/Home/VideoRecommendationBadgePolicy.swift` | 视频卡内联强调标签（浅底圆角、单行省略、最大宽度；统一点赞/推荐理由与已关注形态） |
| `home/components/cards/WallpaperCardBlur.kt` | `Features/Home/WallpaperCardBlurPolicy.swift` | 壁纸卡片背景模糊（0.5 采样缩放、36dp 半径、根坐标对齐、裁切卡片范围与图层复用） |
| `home/components/cards/WallpaperCardTonePolicy.kt` | `Features/Home/WallpaperCardTonePolicy.swift` | 保留壁纸色相/限制色度/对比度回退的卡片衬色与中性毛玻璃衬色 |
| `home/components/cards/WallpaperPaletteStore.kt` | `Features/Home/WallpaperPaletteStorePolicy.swift` | 壁纸取色调色板缓存（URI+可见区域+尺寸作键、亮度带分级、软件解码重试与取消透传） |
| `home/components/liquid/CombinedBackdrop.kt` | `Features/Home/CombinedBackdropPolicy.swift` | 页面 backdrop 先采样、着色 Tab 捕获后采样，作为液态指示器单一采样源 |
| `home/components/liquid/InnerShadow.kt` | `Features/Home/InnerShadowPolicy.swift` | 内阴影默认参数与安全换算（半径/透明度钳制，空阴影回退透明零偏移） |
| `home/components/liquid/Lens.kt` | `Features/Home/LensPolicy.swift` | 首页液态玻璃 lens 透传参数（与设计系统控件共用同一 Kyant lens） |
| `home/components/liquid/StableBackdrop.kt` | `Features/Home/StableBackdropPolicy.swift` | 稳定 backdrop 身份并仅转发当前录制源（不混合祖先采样/不冻结旧像素） |
| `home/components/liquid/Vibrancy.kt` | `Features/Home/Vibrancy.swift` | 玻璃背景饱和度控制（钳制 0...2，亮度 0/对比度 1） |
| `home/components/miuix/DampedDragAnimation.kt` | `Features/Home/DampedDragAnimationPolicy.swift` | 悬浮坞阻尼拖拽（速度按跨度归一、主/交叉轴阈值与 WAIT/START/CANCEL 三态） |
| `home/components/miuix/DragGestureInspector.kt` | `Features/Home/DragGestureInspectorPolicy.swift` | 主 pass 手势检查（首 down 立即回调起点与零位移，抬起结束、取消回调取消） |
| `home/components/miuix/InteractiveHighlight.kt` | `Features/Home/InteractiveHighlightPolicy.swift` | Miuix 交互高亮（按压与位置动画、连续圆角；可复用外部按压弹簧；指针光与动效光叠加） |
| `home/components/miuix/InteractiveHighlightMotionSpec.kt` | `Features/Home/InteractiveHighlightMotionSpec.swift` | 交互高亮按压/位置弹簧参数 |
| `home/components/miuix/InteractiveHighlightPalette.kt` | `Features/Home/InteractiveHighlightPalette.swift` | 按压高亮前景色 |
| `home/policy/HomeBottomBarModePolicy.kt` | `Features/Home/HomeBottomBarModePolicy.swift` | 侧边导航/滚动隐藏/常显/常隐的底栏基础可见性 |
| `home/policy/HomeBottomBarScrollPolicy.kt` | `Features/Home/HomeBottomBarScrollPolicy.swift` | 首页底栏滚动显隐意图、采样门槛与 chrome 偏移 |
| `home/policy/HomeFeedScrollRestorePolicy.kt` | `Features/Home/HomeFeedScrollRestorePolicy.swift` | 首页滚动锚点捕获/返回目标校准/恢复计划与底栏占位 |
| `home/policy/HomePagerSyncPolicy.kt` | `Features/Home/HomePagerSyncPolicy.swift` | 首页 Pager 用户滚动/分类内嵌/同步切换/初始页与回退分类 |
| `home/policy/HomeScrollCoordinator.kt` | `Features/Home/HomeScrollCoordinator.swift` | 首页顶栏折叠/回弹/嵌入式页顶部留白/预滚动分配与全局滚动偏移更新 |
| `home/subscription/ArticleNoteDraftPolicy.kt` | `Features/Article/ArticleNoteDraftPolicy.swift` | 文章摘录/提取式摘要生成视频笔记文档 |
| `home/subscription/ArticleNoteEditorSheet.kt` | `Features/Discover/ArticleNoteEditorSheetPolicy.swift` | 文章笔记编辑面板（草稿文本、撤销重做栈、AI 助手、删除确认、保存门控与 IME 内边距） |
| `home/subscription/SubscriptionArticleReadingPolicy.kt` | `Features/Home/SubscriptionArticleReadingPolicy.swift` | 订阅文章分享文案过滤空行与仅保留 http(s) 链接 |
| `home/subscription/SubscriptionBottomTabScreen.kt` | `Features/Home/SubscriptionBottomTabScreenPolicy.swift` | 订阅底栏页（搜索/新建/文件夹/编辑/全已读/刷新动作、编辑模式多选与批量删除） |
| `home/subscription/SubscriptionFeedFilterPolicy.kt` | `Features/Home/SubscriptionFeedFilterPolicy.swift` | 订阅分组摘要/分类 chip/同步后选中分组/未读计数与筛选 |
| `home/subscription/SubscriptionFeedPage.kt` | `Features/Home/SubscriptionFeedPagePolicy.swift` | 订阅源页（8dp 纵向间距、工具栏状态、文章解析模型与网格/双指默认参数） |
| `list/CommonListAlignedRows.kt` | `Features/Discover/CommonListAlignedRows.swift` | 合集资源独占整行、普通视频按列数分组的列表行布局 |
| `list/CommonListAppearancePolicy.kt` | `Features/Profile/CommonListAppearancePolicy.swift` | 通用列表卡片外观/顶栏折叠位移/收藏头部布局 |
| `list/CommonListBackToTopPolicy.kt` | `Features/Common/CommonListBackToTopPolicy.swift` | 通用列表回到顶部按钮显示阈值 |
| `list/CommonListHeaderLayoutPolicy.kt` | `Features/Common/CommonListHeaderLayoutPolicy.swift` | 历史页/折叠顶栏/采样内容时列表滚动到顶栏下方 |
| `list/CommonListMotionSpec.kt` | `Features/Common/CommonListMotionSpec.swift` | 通用列表共享元素弹簧阻尼 0.82/刚度 260 |
| `list/CommonListPaginationPolicy.kt` | `Features/Profile/CommonListPaginationPolicy.swift` | 通用列表加载更多归属、分页快照与渲染 key 去重 |
| `list/CommonListScreen.kt` | `Features/Profile/CommonListScreenPolicy.swift` | 通用列表（收藏三模式、全播回退过滤与详情键→资源 aid 集合） |
| `list/CommonListSearchPolicy.kt` | `Features/Home/CommonListSearchPolicy.swift` | 列表视频按标题/UP 主过滤与空结果继续加载条件 |
| `list/CommonListVideoNavigationPolicy.kt` | `Features/Profile/CommonListVideoNavigationPolicy.swift` | 通用列表视频点击 lookupKey/bvid/cid/封面/竖屏导航请求解析 |
| `list/FavoriteCategoryPolicy.kt` | `Features/Profile/FavoriteCategoryPolicy.swift` | 收藏分区列数/批量选择/原生页面/搜索范围与卡片形态 |
| `list/FavoriteCategoryScreen.kt` | `Features/Profile/FavoriteCategoryScreenPolicy.swift` | 收藏分类页（瀑布流列数与 16:9 封面、长按进多选与批量删除/移动门控、分页游标与加载更多、分区键与状态恢复键、空/错误判定与工具条显隐） |
| `list/FavoriteCollectionPolicy.kt` | `Features/Discover/FavoriteCollectionPolicy.swift` | 收藏夹路由/媒体 ID/预览封面/标签、订阅夹合并去重、查询过滤与重试请求 |
| `list/FavoriteCoverCropPolicy.kt` | `Features/Profile/FavoriteCoverCropPolicy.swift` | 收藏夹封面裁剪变换/裁剪矩形与回填封面优先级 |
| `list/FavoriteDragSelection.kt` | `Features/Discover/FavoriteDragSelectionPolicy.swift` | 收藏夹拖动选择（锚点区间并集上次选区、反向恢复、边缘自动滚动阈值） |
| `list/FavoriteFolderCardList.kt` | `Features/Discover/FavoriteFolderCardListPolicy.swift` | 收藏文件夹双栏（>=840dp 与 0.36 主栏比例、详情列数 1-4、空态判定） |
| `list/FavoriteFolderCoverPrefetchPolicy.kt` | `Features/Profile/FavoriteFolderCoverPrefetchPolicy.swift` | 收藏夹补封面目标筛选与预取前缀终点 |
| `list/FavoriteFolderEditorDialog.kt` | `Features/Profile/FavoriteFolderEditorDialogPolicy.swift` | 收藏夹编辑弹层（0.55 屏高、保存中禁输入/返回/点外、名称/封面/简介 2~4 行/私有开关文案、确认需标题非空、裁剪解码 2560 上限与读图失败文案） |
| `list/FavoriteFolderManagementActions.kt` | `Features/Discover/FavoriteFolderManagementActionsPolicy.swift` | 收藏夹概览菜单（忙碌禁用；AI 解读、盲盒/选择/随机/稍后再看等入口按可用性显隐与禁用） |
| `list/FavoriteManagementPolicy.kt` | `Features/Profile/FavoriteManagementPolicy.swift` | 收藏夹私有位、管理权限、批量操作权限与分享文案 |
| `list/FavoritePagingSources.kt` | `Features/Discover/FavoriteFolderPagingPolicy.swift` | 订阅收藏夹分页去重与按总数/页大小判定下一页 |
| `list/FavoritePersonalCard.kt` | `Features/Discover/FavoritePersonalCardPolicy.swift` | 收藏个人卡片（封面/UP 徽标/标题、移除关闭按钮、共享转场与跨页状态） |
| `list/FavoritePersonalCardSkeleton.kt` | `Features/Discover/FavoritePersonalCardSkeletonPolicy.swift` | 收藏个人卡片骨架复用真实卡片壳/封面宽度/排版；占位文字 65% 高度骨架块 |
| `list/FavoritePlaybackPolicy.kt` | `Features/Profile/FavoritePlaybackPolicy.swift` | 收藏夹外部播放列表构建与翻页/使用条件 |
| `list/HistoryDeletePolicy.kt` | `Features/Profile/HistoryDeletePolicy.swift` | 历史记录 render/lookup/delete key、删除动画模式、会话与并行度 |
| `list/HistoryFilterPolicy.kt` | `Features/Profile/HistoryFilterPolicy.swift` | 历史内容筛选、分页加载更多、静止页筛选回写与 Pager 同步判定 |
| `list/HistoryFilterTabChromePolicy.kt` | `Features/Profile/HistoryFilterTabChromePolicy.swift` | 历史筛选液态 Dock/原生 chip 规格与 5/4 项宽度档位 |
| `list/HistoryMemoryCard.kt` | `Features/Discover/HistoryMemoryCardPolicy.swift` | 历史记忆卡（标题/封面/观看进度、移除、趋势图与 AI 摘要入口、进入完整历史） |
| `list/HistoryMemoryPolicy.kt` | `Features/Profile/HistoryMemoryPolicy.swift` | 那年今日/久违重温拾遗记录选择与封面归一化 |
| `list/HistoryNavigationPolicy.kt` | `Features/Profile/HistoryNavigationPolicy.swift` | 历史卡业务类型/展示/整卡跳转目标与续播位置解析 |
| `list/HistoryPaginationPolicy.kt` | `Features/Profile/HistoryPaginationPolicy.swift` | 历史分页按 render key 去重后追加 |
| `list/HistoryPagingSource.kt` | `Features/Discover/HistoryPagingPolicy.swift` | 历史分页游标（搜索页码 / 服务端 max+viewAt+business）与乐观删除编辑层 |
| `list/HistoryPersonalCard.kt` | `Features/Discover/HistoryPersonalCardPolicy.swift` | 历史记录个人卡（6 类业务标签、HIDDEN/INFO/COVER 位置与仅 ARCHIVE 可加稍后看） |
| `list/HistoryPlaybackPolicy.kt` | `Features/Profile/HistoryPlaybackPolicy.swift` | 历史播放 cid 回退、秒级续播位置与显示进度 |
| `list/HistoryRecapCard.kt` | `Features/Discover/HistoryRecapCardPolicy.swift` | 历史回顾卡片（今日/本周/本月窗口、约 N 小时/分钟时长文案、UP 排行展开与快照缓存） |
| `list/InteractionVideosPagingSource.kt` | `Features/Discover/InteractionVideosPagingPolicy.swift` | 点赞/投币列表按服务端页码加载、bvid/ID 去重与重复页终止 |
| `list/ListScopedSearchPolicy.kt` | `Features/Common/ListScopedSearchPolicy.swift` | 底栏页内搜索开关与历史/收藏/稍后再看/动态通道解析 |
| `list/ListViewModel.kt` | `Features/Profile/ListViewModelPolicy.swift` | 通用列表（20/1 分页、加载清错、历史渲染/查找 key 与 unknown 回退、all→nil 与 3 次/300ms 删除退避） |
| `list/PersonalRecapCardRenderer.kt` | `Features/Discover/PersonalRecapCardRendererPolicy.swift` | 年度回顾分享卡渲染（1080 宽、Pictures/BiliPai/Recap 路径、yyyy.MM.dd 日期与文件复用） |
| `list/PersonalRecapCharts.kt` | `Features/Discover/PersonalRecapChartsPolicy.swift` | 年度回顾活跃分桶（小时桶统计、越界丢弃、峰值归一与无障碍描述） |
| `list/PersonalRecapPolicy.kt` | `Features/Profile/PersonalRecapPolicySpec.swift` | 个人回顾（今日/7 天/30 天窗口、RSS  首段聚合最常读源、视频 3 类业务与 progress=-1 全时长、UP 排序与翻页终止） |
| `list/PersonalRecapScreen.kt` | `Features/Profile/PersonalRecapScreenPolicy.swift` | 观看与阅读统计页（日期格式 yyyy.MM.dd、纪念短评过滤与按月分组、来源筛选片 ALL 前缀、完成率公式、三窗口键与三纪念类型、加载/错误/空态判定） |
| `list/PersonalRecapShareSheet.kt` | `Features/Discover/PersonalRecapShareSheetPolicy.swift` | 年度回顾分享面板（预览图、保存图片、系统分享、复制链接、触感与导航栏内边距） |
| `list/PersonalRecapUpSortPolicy.kt` | `Features/Profile/PersonalRecapUpSortPolicy.swift` | 年度回顾 UP 主按视频数/估算时长排序与占比 |
| `list/PersonalRecapUpsScreen.kt` | `Features/Discover/PersonalRecapUpsScreenPolicy.swift` | 回顾 UP 主榜页（排序模糊过渡与 descending 规则、滚动键窗+排序、摘要文案与零时长/不完整提示、空态两文案、条目 44dp 头像与占比） |
| `list/PersonalRecapUpsViewModel.kt` | `Features/Discover/PersonalRecapUpsStatePolicy.swift` | 年度回顾 UP 统计按时间窗缓存、重复选择同窗不重载、失败仅记错误 |
| `list/PersonalRecapWindowSelector.kt` | `Features/Discover/PersonalRecapWindowSelectorPolicy.swift` | 年度回顾时间窗选择器（横向可选、最小高度 48dp、12/8dp 内边距、Tab 角色） |
| `list/VideoProgressDisplayPolicy.kt` | `Features/Profile/VideoProgressDisplayPolicy.swift` | 移动端列表入口转发共享进度显示策略 |
| `list/WatchLaterDestinationDialog.kt` | `Features/Discover/WatchLaterDestinationPolicy.swift` | 稍后再看存放位置选择（官方/收藏夹、读取/保存失败文案、账号切换丢弃旧结果） |
| `live/LiveAreaDetailScreen.kt` | `Features/Live/LiveAreaDetailScreenPolicy.swift` | 直播分区详情（分区 Tab 选择、房间分页 1 起始与加载/更多/错误状态） |
| `live/LiveAreaScreen.kt` | `Features/Live/LiveAreaScreenSpecPolicy.swift` | 直播分区索引页（收藏标签可同步条件 mid+token、reload+账号加载键、并发取分区与本地标签、远端失败/分区失败文案、结束编辑防重入与仅本地提交分支） |
| `live/LiveAreaScreenPolicy.kt` | `Features/Live/LiveAreaScreenPolicy.swift` | 直播分区热标优先稳定排序、收藏标签切换、父分区 Tab 宽度与液态指示器条件 |
| `live/LiveAudioOnlyPlaybackPolicy.kt` | `Features/Live/LiveAudioOnlyPlaybackPolicy.swift` | 直播音频模式画面/弹幕禁用、纹理表面选择与音轨参数 |
| `live/LiveBiliPaiVisualPolicy.kt` | `Features/Live/LiveBiliPaiVisualPolicy.swift` | 直播间首页/聊天输入/面板/播放器控件/徽章等视觉规格与颜色回退 |
| `live/LiveBlockEditor.kt` | `Features/Live/LiveBlockEditorPolicy.swift` | 直播屏蔽词编辑器（标题/昵称/内容字段、空白与重复校验、写入过滤规则、取消透传） |
| `live/LiveBrowseRequestPolicy.kt` | `Features/Live/LiveBrowseRequestPolicy.swift` | 直播列表刷新/加载更多请求所有权、成功失败与失效处理 |
| `live/LiveCardContainerTransition.kt` | `Features/Live/LiveCardContainerTransitionPolicy.swift` | 直播卡容器转场（启用条件、切换前捕获图层、释放清理、超时回退与伴生修饰） |
| `live/LiveCdnHealthStore.kt` | `Features/Live/LiveCdnHealthPolicy.swift` | 直播 CDN 延迟 EWMA、连续故障冷却（45s/120s/300s）与按健康度排序线路 |
| `live/LiveChromePalette.kt` | `Features/Live/LiveChromePalette.swift` | 直播间浅/深色界面调色板（强调色/背景/表面/气泡/边框/文字） |
| `live/LiveContentFilterProjection.kt` | `Features/Live/LiveContentFilterProjection.swift` | 直播推荐可见房间计数、自动补页门控与直播屏蔽规则匹配 |
| `live/LiveCoverSaveDialog.kt` | `Features/Live/LiveCoverSaveDialogPolicy.swift` | 直播封面保存确认弹窗（展示标题、保存中不可重复触发、结果提示后关闭） |
| `live/LiveDanmakuAdvancedSettings.kt` | `Features/Live/LiveDanmakuAdvancedSettingsPolicy.swift` | 直播弹幕高级设置（样式与字号预览/保存分离、文字色、大量模式、静态转滚动、固定速度） |
| `live/LiveDanmakuDraftPolicy.kt` | `Features/Live/LiveDanmakuDraftPolicy.swift` | 直播弹幕草稿选中文本替换为表情标记并重置光标/组合区 |
| `live/LiveDanmakuFilterPolicy.kt` | `Features/Live/LiveDanmakuFilterPolicy.swift` | 直播弹幕屏蔽规则匹配、纯表情弹幕判定与命中原因 |
| `live/LiveDanmakuInfoPolicy.kt` | `Features/Live/LiveDanmakuInfoPolicy.swift` | 直播弹幕完整 JSON 编码与勋章名称/等级/颜色解析 |
| `live/LiveDanmakuInteractionPolicy.kt` | `Features/Live/LiveDanmakuInteractionPolicy.swift` | 直播弹幕互动归属房间解析 |
| `live/LiveDanmakuSettingsPolicy.kt` | `Features/Live/LiveDanmakuSettingsPolicy.swift` | 直播弹幕横竖屏/全屏样式选择、拖动预览覆盖与已保存样式值查询 |
| `live/LiveDraftPreviewPolicy.kt` | `Features/Live/LiveDraftPreviewPolicy.swift` | 直播草稿可预览文字表情资源与文本分段 |
| `live/LiveFeedbackDialog.kt` | `Features/Live/LiveFeedbackDialogPolicy.swift` | 直播间反馈弹窗（提交中防重复；成功关闭提示；失败转可读文案；按房间隔离状态） |
| `live/LiveFirstFrameIcon.kt` | `Features/Live/LiveFirstFrameIconPolicy.swift` | 首帧模式使用 F 字标记，24dp 网格、EvenOdd 填充、与普通封面图片图标区分 |
| `live/LiveFollowRowState.kt` | `Features/Live/LiveFollowRowState.swift` | 关注横栏位置与已处理刷新轮次保存，重挂载不重复消费旧刷新状态 |
| `live/LiveFollowingScreen.kt` | `Features/Live/LiveFollowingScreenPolicy.swift` | 直播关注页（网格列数、刷新空态、登录门槛、开播状态与排序） |
| `live/LiveGridPagination.kt` | `Features/Live/LiveGridPaginationPolicy.swift` | 直播网格分页触发阈值（最后可见项进入末尾 4 项内） |
| `live/LiveHomeAreaSelectionPolicy.kt` | `Features/Live/LiveHomeAreaSelectionPolicy.swift` | 直播首页推荐/关注/分区索引映射、分区条目回退与房间查询参数 |
| `live/LiveHomeCategoryIndicatorPolicy.kt` | `Features/Live/LiveHomeCategoryIndicatorPolicy.swift` | 直播分区选中索引、分段控件规格与跟随滚动目标 |
| `live/LiveHomeSelectableChip.kt` | `Features/Live/LiveHomeSelectableChipPolicy.swift` | 直播首页分区 Chip（Miuix 非玻璃走筛选 Chip；原生 Material3 未开玻璃走原生样式） |
| `live/LiveHomeSkeleton.kt` | `Features/Live/LiveHomeSkeletonPolicy.swift` | 直播首页骨架卡数（按实际可用宽高、列数与封面比例铺满视口） |
| `live/LiveListScreen.kt` | `Features/Live/LiveListScreenPolicy.swift` | 直播列表（封面三级回退、systemCover 空回退 keyframe、分区下标映射与排序标签选项/回退） |
| `live/LiveListTabColorPolicy.kt` | `Features/Live/LiveListTabColorPolicy.swift` | 直播列表 Tab 配色完全由主题色派生（选中/未选中容器与内容色） |
| `live/LiveMatchBracketPolicy.kt` | `Features/Esports/LiveMatchBracketPolicy.swift` | 淘汰赛括号节点/连线/列行布局（64 节点/深度 8 截断）与评分标签 |
| `live/LiveMatchGradeDialog.kt` | `Features/Live/LiveMatchGradeDialogPolicy.swift` | 赛事评分弹窗（未登录引导、直播/视频/评论跳转、评分条目加载与错误态） |
| `live/LiveMatchGradeInteractionPolicy.kt` | `Features/Esports/LiveMatchGradeInteractionPolicy.swift` | 赛事选手评分/评论字段、评论查询分页 JSON 与已确认个人评分合并 |
| `live/LiveMatchGradeViewModel.kt` | `Features/Live/LiveMatchGradeViewModelPolicy.swift` | 赛事评分 ViewModel（身份三元校验、局数 1..99 合并、评论分页去重与到底判定、提交门控与 -101/84088 文案、评论提交版本号与刷新回退） |
| `live/LiveMatchPlayerGradeSheet.kt` | `Features/Live/LiveMatchPlayerGradeSheetPolicy.swift` | 赛事选手评分面板（初始评分、评语、提交条件、评论加载与登录引导） |
| `live/LiveMatchScreen.kt` | `Features/Live/LiveMatchScreenPolicy.swift` | 赛事列表页（选中评分/赛季弹层、游戏或日期变化回顶、分类含全部 0、赛季按钮门控与三态文案、日期前后一天与今天按钮、失败分类提示） |
| `live/LiveMatchSeasonSheet.kt` | `Features/Live/LiveMatchSeasonSheetPolicy.swift` | 赛事赛季弹层（0.85 屏高上限、阶段可见过滤与回退、榜单列宽 44/144/56 与按需增减列、赛程键与占位、页脚四分支与卡片内容态） |
| `live/LiveMatchSeasonViewModel.kt` | `Features/Live/LiveMatchSeasonStatePolicy.swift` | 直播赛事赛季状态（同 seasonId 不重启；切换重置分页；积分榜分组回退；赛程分页与错误） |
| `live/LiveMatchViewModel.kt` | `Features/Live/LiveMatchViewModelPolicy.swift` | 直播赛事页状态（日期/游戏筛选、赛季与赛程分页、加载更多错误、URL 提取 BV 号） |
| `live/LiveMessageEmoteResourcePolicy.kt` | `Features/Live/LiveMessageEmoteResourcePolicy.swift` | 直播间表情包转消息表情资源与解析器（聊天/画面弹幕共用） |
| `live/LivePlaybackPolicy.kt` | `Features/Live/LivePlaybackPolicy.swift` | 直播画质档映射、源候选排序、错误恢复、切源与首帧超时/小窗/最快线路选择 |
| `live/LivePlaybackPreferencesPolicy.kt` | `Features/Live/LivePlaybackPreferencesPolicy.swift` | 直播清晰度选项、CDN 主机归一化校验与替换 CDN 主机保留路径鉴权参数 |
| `live/LivePlayerGesturePolicy.kt` | `Features/Live/LivePlayerGesturePolicy.swift` | 直播手势策略与拖动切换全屏阈值判断 |
| `live/LivePlayerPipPolicy.kt` | `Features/Live/LivePlayerPipPolicy.swift` | 直播画中画按钮显示与后台/画中画暂停判定 |
| `live/LivePlayerScreen.kt` | `Features/Live/LivePlayerScreenPolicy.swift` | 直播播放页（30s 时钟、7 画面比例资源键、副标题回退与播放信号默认值） |
| `live/LivePlayerViewModel.kt` | `Features/Live/LivePlayerViewModelPolicy.swift` | 直播播放器状态（动态统计默认、成功态默认开关、4 事件与本地屏蔽位覆盖 rank/verify） |
| `live/LiveRealtimeMessagePolicy.kt` | `Features/Live/LiveRealtimeMessagePolicy.swift` | 直播实时消息分发（cmd 到动作类型、在线人数/标题更新、开播阻断与大航海去重键） |
| `live/LiveRichDraftPolicy.kt` | `Features/Live/LiveRichDraftPolicy.swift` | 直播富文本草稿编辑投影、回复前缀剥离与残缺表情标记清理 |
| `live/LiveRoomCard.kt` | `Features/Live/LiveRoomCardPolicy.swift` | 直播房间卡（封面比例、标题两行省略、UP 名、人气徽标、系统手势排除与点击长按） |
| `live/LiveRoomChat.kt` | `Features/Live/LiveRoomChatPolicy.swift` | 直播间聊天区状态（消息/醒目留言双列表、标签选中、关注、收起、垂直优先翻页） |
| `live/LiveRoomChromeDecorations.kt` | `Features/Live/LiveRoomChromeDecorationsPolicy.swift` | 直播间顶栏装饰（礼物/榜单/关注/粉丝徽标、颜色过渡与可见性） |
| `live/LiveRoomControlLayer.kt` | `Features/Live/LiveRoomControlLayerPolicy.swift` | 直播间控制层（控制显隐、画面比例切换、状态栏内边距、玻璃表面与自动隐藏） |
| `live/LiveRoomGridCells.kt` | `Features/Live/LiveRoomGridCells.swift` | 直播房间网格按可用宽度计算列数与列宽分配 |
| `live/LiveRoomLayout.kt` | `Features/Live/LiveRoomLayoutSpecPolicy.swift` | 直播间窗口布局（标题玻璃与桌面全屏门控、封面环境光条件、铰链双栏、聊天宽/高/位置与播放器高度分模式、遮罩高度 132/280dp 与背景 0.6） |
| `live/LiveRoomLayoutPolicy.kt` | `Features/Live/LiveRoomLayoutPolicy.swift` | 直播房间方向/布局模式、互动窗口尺寸、分栏宽度与开播时长 |
| `live/LiveRoomMetadataPolicy.kt` | `Features/Live/LiveRoomMetadataPolicy.swift` | 实时标题/观看数/高能榜与视频方向合并，旧快照不覆盖 |
| `live/LiveRoomPanels.kt` | `Features/Live/LiveRoomPanelsPolicy.swift` | 直播间面板开关状态、超聊/聊天菜单窗口焦点跟踪与播放器输入屏蔽判定 |
| `live/LiveRoomPreferences.kt` | `Features/Live/LiveRoomPreferencesPolicy.swift` | SuperChat 样式预览合并与弹幕拖动/待确认提交状态机 |
| `live/LiveRoomTheme.kt` | `Features/Live/LiveRoomThemePolicy.swift` | 直播间深色播放配色与用户主色；菜单材质跟随液态玻璃开关，关闭原生弹窗与顶/底栏模糊 |
| `live/LiveRoomUpdates.kt` | `Features/Live/LiveRoomUpdatesPolicy.swift` | 高频列表在自身内容边界订阅；隐藏页取快照；计数只在数量变化时更新 |
| `live/LiveSearchResults.kt` | `Features/Live/LiveSearchResultsPolicy.swift` | 直播搜索结果状态（去重合并、总数/下一页/是否还有更多与错误分流） |
| `live/LiveSearchScreen.kt` | `Features/Live/LiveSearchScreenPolicy.swift` | 直播搜索页（用户键 uid 否则 -roomid、提交去空白、清空/重载/回顶、数字关键词开房、页签同页回顶、输入最小高 48dp 与状态栏回顶门控） |
| `live/LiveShieldRules.kt` | `Features/Live/LiveShieldRules.swift` | 直播屏蔽等级/排名/认证规则更新、失败收集、云端回读合并与保存流程 |
| `live/LiveSuperChatExpiryPolicy.kt` | `Features/Live/LiveSuperChatExpiryPolicy.swift` | SuperChat 默认/短时限、结束时间、倒计时、去重与浮层显示 |
| `live/LiveSuperChatMenuPausePolicy.kt` | `Features/Live/LiveSuperChatMenuPausePolicy.swift` | SuperChat 多菜单引用计数暂停与关闭后恢复秒数计算 |
| `live/components/DanmakuEmoticonMapper.kt` | `Features/Live/DanmakuEmoticonMapper.swift` | 直播弹幕表情映射合并与 [xxx] 文本分段解析 |
| `live/components/LiveChatAutoFollow.kt` | `Features/Live/LiveChatAutoFollowPolicy.swift` | 直播聊天自动跟随门控、手动滚动跟随状态与长消息末尾溢出 |
| `live/components/LiveChatSection.kt` | `Features/Live/LiveChatSectionPolicy.swift` | 直播聊天区（窗口注册回调、弹幕正文 trim 非空可复制与输入栏/点赞显隐） |
| `live/components/LiveContributionRankSheet.kt` | `Features/Live/LiveContributionRankSheetPolicy.swift` | 直播贡献榜弹层（横屏满高竖屏 0.7、初始页下标钳制、同页回顶与禁止手势 pager、列表状态按 roomId 分榜保留、玻璃指示器自适应） |
| `live/components/LiveDanmakuActionToolbar.kt` | `Features/Live/LiveDanmakuActionToolbarPolicy.swift` | 直播弹幕操作条（复制/查看用户/举报；横向滚动、弹窗按锚点定位并翻转） |
| `live/components/LiveDanmakuControlIcon.kt` | `Features/Live/LiveDanmakuControlIconPolicy.swift` | 直播弹幕入口复用视频字形，保留独立开启/关闭状态（E803/E802、22dp） |
| `live/components/LiveInteractionSheets.kt` | `Features/Live/LiveInteractionSheetsPolicy.swift` | 直播互动弹层（屏蔽设置两页签、登录/更新中不可添加与登录同步提示） |
| `live/components/LiveLandscapeInteractionWindow.kt` | `Features/Live/LiveLandscapeInteractionWindowPolicy.swift` | 横屏直播互动窗口（展开收起、拖动位置钳制、全屏切换、设置与关闭入口） |
| `live/components/LiveMatchBracket.kt` | `Features/Esports/LiveMatchBracketLogicPolicy.swift` | 赛事对阵图（208x184/240/200 几何、比分显示 status∈2..3 或胜者、胜者加粗、待定/破折号与评分按钮门控） |
| `live/components/LiveMedalBadge.kt` | `Features/Live/LiveMedalBadgePolicy.swift` | 直播粉丝勋章文案（名称 + 粗体等级）、10sp 字号与 6/3dp 内边距 |
| `live/components/LiveMoreRoomsSheet.kt` | `Features/Live/LiveMoreRoomsSheetSpecPolicy.swift` | 更多直播间弹层（横 0.92 竖 0.70 高、同分区优先回退推荐、标题按分区名切换、列表 16/8 与 10 间距、封面 136dp 16:9、角标 0.58、空态三分支） |
| `live/components/LivePlaybackPreferencesDialog.kt` | `Features/Live/LivePlaybackPreferencesDialogPolicy.swift` | 直播播放偏好弹层（四页状态机、默认值 10000/250/开/开/关、0.78 屏高与侧栏、保存门控、画质切换按网络触发刷新、CDN 归一保存） |
| `live/components/LivePlayerControls.kt` | `Features/Live/LivePlayerControlsPolicy.swift` | 直播播放器控件（上下遮罩、字幕/弹幕/横屏发送胶囊显隐与 3.5s 自动隐藏） |
| `live/components/LivePlayerStatus.kt` | `Features/Live/LivePlayerStatusPolicy.swift` | 全屏控制栏电量百分比换算与文案 |
| `live/components/LiveRichDanmakuEditor.kt` | `Features/Live/LiveRichDanmakuEditorPolicy.swift` | 直播富文本弹幕编辑器（表情 span、@ 提及、30 字上限、选区替换与 IME 输入） |
| `live/components/LiveRoomMedalPanel.kt` | `Features/Live/LiveRoomMedalPanelPolicy.swift` | 直播勋章面板（is_light/is_lighted 点亮、1500/2500ms 轻量刷新与背景色变化停轮询） |
| `live/components/LiveRoomSheetHost.kt` | `Features/Live/LiveRoomSheetHostPolicy.swift` | 直播间弹层宿主（横屏或屏宽≥600dp 走 SideSheet，否则底部弹层） |
| `live/components/LiveSendDanmakuSheet.kt` | `Features/Live/LiveSendDanmakuSheetPolicy.swift` | 直播弹幕发送底部栏（草稿与表情共享、权限门槛提示、发送中禁用、清空与返回处理） |
| `live/components/LiveShareToMessageSheet.kt` | `Features/Share/LiveShareToMessageSheetPolicy.swift` | 直播分享到消息（payload 字段与默认值、成功文案资源 w12_live_shared_to_count_fmt） |
| `live/components/LiveStreamSourceSheet.kt` | `Features/Live/LiveStreamSourceSheetPolicy.swift` | 直播清晰度/线路源面板（源列表、当前选中、切换中禁用、清晰度标签与不可用提示） |
| `live/components/LiveSuperChatFlashOverlay.kt` | `Features/Live/LiveSuperChatFlashOverlayPolicy.swift` | 醒目留言全屏浮层（自动消失时长、点击关闭、上下滑入淡出、最大宽度与队列） |
| `live/components/LiveSuperChatSection.kt` | `Features/Live/LiveSuperChatSectionPolicy.swift` | 醒目留言区（卡片 key 组合、倒计时时钟运行条件、空态与持久显示） |
| `live/components/LiveSuperChatStrip.kt` | `Features/Live/LiveSuperChatStripPolicy.swift` | 醒目留言横条（按过期时间移除、按金额取前 6 条、未读计数与点击定位） |
| `live/components/LiveViewerAvatar.kt` | `Features/Live/LiveViewerAvatarPolicy.swift` | 直播间观众头像规范化、空值占位、圆形裁剪与裁剪填充 |
| `live/components/LiveVotePanel.kt` | `Features/Live/LiveVotePanelPolicy.swift` | 直播投票面板（选项票数百分比取整、总票数 0 时全 0、结束状态、我的已投选项） |
| `livesite/LiveSite.kt` | `Features/Live/LiveSite.swift` | 第三方直播站点抽象、分类/房间/详情/画质/流模型 |
| `livesite/LiveSiteRegistry.kt` | `Features/Live/LiveSiteRegistry.swift` | 第三方直播站点注册表（按注册顺序枚举、按 id 查找） |
| `livesite/huya/HuyaAnticode.kt` | `Features/Live/HuyaAnticode.swift` | 虎牙 anticode 签名参数生成、查询串解析与 32 位旋转 |
| `livesite/huya/HuyaLiveSite.kt` | `Features/Live/HuyaLiveSitePolicy.swift` | 虎牙直播站点（平台标识、清晰度映射 ORIGIN/HIGH/LOW、房间解析与可用线路） |
| `login/BiliPaiQrDecoder.kt` | `Features/Login/BiliPaiQrDecoderPolicy.swift` | YUV 亮度帧旋转、相册 2 的幂采样与登录/接力二维码载荷校验 |
| `login/BiliPaiTransferChunks.kt` | `Features/Login/BiliPaiTransferChunks.swift` | 设备传输二维码分块 Base64URL 编码拆分、解析与校验合并 |
| `login/BiliPaiTransferContent.kt` | `Features/Login/BiliPaiTransferContentPolicy.swift` | 互传内容清单（六类选择、空选择校验、按 ID 排序导出与缺失项错误文案） |
| `login/BiliPaiTransferCrypto.kt` | `Features/Login/BiliPaiTransferCryptoPolicy.swift` | 扫码迁移加密信封（RSA-OAEP-SHA256 包裹 AES 密钥、AES-GCM、GZIP、SHA256withRSA 与有效期校验） |
| `login/BiliPaiTransferKeyStore.kt` | `Features/Login/BiliPaiTransferKeyStore.swift` | 二维码传输设备身份 RSA 2048 密钥对（安全存储、X.509 SPKI 导出与 SHA-256 指纹） |
| `login/BiliPaiTransferScanner.kt` | `Features/Login/BiliPaiTransferScannerPolicy.swift` | 扫码器相机选择（后摄优先/前摄兜底）与 EXIF 方向 90/180/270 角度映射 |
| `login/BiliPaiTransferSession.kt` | `Features/Login/BiliPaiTransferSessionPolicy.swift` | 扫码迁移会话状态（接收/发送模式与 7 态机、信封分片非空校验、取消透传与确认超时） |
| `login/BilibiliLoginQr.kt` | `Features/Login/BilibiliLoginQr.swift` | 解析网页/TV 登录二维码链接、校验 32 位 hex key 与生成确认页/来源地址 |
| `login/CaptchaManager.kt` | `Features/Login/CaptchaManagerPolicy.swift` | 极验 WebView 验证与 RSA 密码加密（Android JS 桥、salt+password、PKCS1Padding、渲染崩溃回收） |
| `login/CaptchaWebActivity.kt` | `Features/Login/CaptchaWebActivityPolicy.swift` | 极验 Captcha 透明宿主参数与结果键（gt/challenge 为空直接失败；NO_USER_ACTION 标记） |
| `login/GeetestConfigPolicy.kt` | `Features/Login/GeetestConfigPolicy.swift` | 解析极验配置 JSON、错误原因与补全 gt/challenge/offline/product 等字段 |
| `login/LoginAppAuthPolicy.kt` | `Features/Settings/LoginAppAuthPolicy.swift` | Android-HD 短信/密码登录参数构建（appkey/设备/预编码字段） |
| `login/LoginCaptchaRetryPolicy.kt` | `Features/Login/LoginCaptchaRetryPolicy.swift` | 解析 -105 重试 URL 中 recaptcha_token/gee_gt/gee_challenge 并解码 |
| `login/LoginComponents.kt` | `Features/Login/LoginComponentsPolicy.swift` | 登录页调色板（深浅 0.28/0.16 遮罩、0.46/0.58 叠加、三色光球与 0.42 禁用透明度） |
| `login/LoginCookieImportPolicy.kt` | `Features/Login/LoginCookieImportPolicy.swift` | 解析 Cookie/Set-Cookie 头、去除引号、提取 SESSDATA/bili_jct/buvid3/DedeUserID；已接入 CredentialVault.absorbCookieHeader |
| `login/LoginPhonePolicy.kt` | `Features/Login/LoginPhonePolicy.swift` | 国际地区兜底列表、号码位数范围校验、地区过滤/默认地区、短信 cid 与验证码弹窗布局 |
| `login/LoginRiskPolicy.kt` | `Features/Settings/LoginRiskPolicy.swift` | 密码登录风控挑战识别、风控 URL 解析、安全中心短信与 OAuth 参数 |
| `login/LoginScreen.kt` | `Features/Login/LoginScreenPolicy.swift` | 登录页（6 登录方式与传输开关、TV 扫码推荐理由与 Sms/Password 验证码请求类型） |
| `login/LoginUtils.kt` | `Features/Login/LoginUtils.swift` | Web 登录页布局优化注入 JS 常量 |
| `login/LoginViewModel.kt` | `Features/Login/LoginViewModelPolicy.swift` | 登录 ViewModel（13 种 LoginState、默认 Loading、默认 TV 二维码以取 access_token、轮询门控与扫码转态、密码登录 status=2 风险分流、验证码请求键与错误文案、512px 二维码与 1500ms 轮询间隔） |
| `login/OfficialQrAuthorizationContent.kt` | `Features/Login/OfficialQrAuthorizationContentPolicy.swift` | 官方扫码授权内容（状态分支、方形二维码比例、重试与取消、错误弹窗） |
| `login/OfficialQrAuthorizationService.kt` | `Features/Login/OfficialQrAuthorizationServicePolicy.swift` | 官方扫码授权（会话仅比 sessData/csrf/mid、6 条错误、有效性/账号不一致/会话变化/缺 access_key/缺详情门控与 Web 码场景） |
| `login/OfficialQrAuthorizationViewModel.kt` | `Features/Login/OfficialQrAuthorizationStatePolicy.swift` | 官方扫码授权（授权他机绝不登录本机；检查/授权中/成功/失败状态；地点不同提示） |
| `login/PiliPlusLoginIdentityPolicy.kt` | `Features/Settings/PiliPlusLoginIdentityPolicy.swift` | Android-HD 登录身份 buvid/deviceId 生成与随机串 |
| `login/PiliPlusLoginIdentityStore.kt` | `Features/Settings/PiliPlusLoginIdentityStore.swift` | buvid 本地持久化与 deviceId 进程级缓存 |
| `login/QrTransferModels.kt` | `Features/Login/BiliPaiTransferCodec.swift` | 设备间传输请求/信封模型、载荷版本与二维码编解码校验（长度/前缀/过期/公钥指纹） |
| `login/TvQrConfirmationPolicy.kt` | `Features/Login/TvQrConfirmationPolicy.swift` | 校验 SESSDATA/CSRF 合法性并构造 TV 扫码确认 Cookie |
| `matchinfo/MatchInfoScreen.kt` | `Features/Discover/MatchInfoScreenSpecPolicy.swift` | 赛事详情页（评论类型 27、标题空回退、状态副标题三分支与直播主色、比分 2..3 才显示否则 VS、按钮显隐与回放 BV 提取） |
| `matchinfo/MatchInfoViewModel.kt` | `Features/Discover/MatchInfoStatePolicy.swift` | 比赛详情加载/刷新状态机（同 cid 已有结果不重载、过期请求丢弃） |
| `message/ChatEmotePanel.kt` | `Features/Message/ChatEmotePanelPolicy.swift` | 聊天表情面板（固定 260dp 高、网格随宽调列、加载/错误重试、选中后保留面板连续输入） |
| `message/ChatMessageMutationPolicy.kt` | `Features/Message/ChatMessageMutationPolicy.swift` | 按 msg_key 本地标记私信撤回状态 |
| `message/ChatScreen.kt` | `Features/Message/ChatScreenPolicy.swift` | 私信聊天页（16:9 大视频封面、输入坞与列表底部内边距公式、小窗最小化避让、草稿键含账号身份、账号身份回退、发送清空判定、RESUMED 5s 轮询门控、滚动跟随快照） |
| `message/ChatSettingsScreen.kt` | `Features/Message/ChatSettingsScreenPolicy.swift` | 聊天设置页（按 talkerId 加载用户与会话控制信息、离开清理错误、屏蔽/拦截确认与返回） |
| `message/ChatStructuredMessages.kt` | `Features/Message/ChatStructuredMessages.swift` | 私信通知/推荐卡片/提示消息 JSON 解析 |
| `message/ChatTimelinePolicy.kt` | `Features/Message/ChatTimelinePolicy.swift` | 私信消息 key、已读序号推进与历史/重叠消息合并排序 |
| `message/ChatViewModel.kt` | `Features/Message/ChatViewModelPolicy.swift` | 私信会话状态（图片 15MiB 上限、视频预览缓存 128 条、最小 seqno 与错误字段清洗） |
| `message/ForegroundMessageRefreshRequests.kt` | `Features/Message/ForegroundMessageRefreshRequests.swift` | 前台消息刷新目标绑定/解绑、在途状态与身份匹配请求转交 |
| `message/ForegroundMessageSync.kt` | `Features/Message/ForegroundMessageSyncPolicy.swift` | 前台消息同步（前台 RESUMED 且窗口聚焦才轮询、按会话键过滤新私信、超时与失败重试） |
| `message/InboxScreen.kt` | `Features/Message/InboxScreenPolicy.swift` | 私信收件箱（RESUMED 刷新、多选切换与删除门控、未读角标 99+、空/错误/刷新分支、顶部四入口键、BackHandler 退出多选、会话点击目标三元组） |
| `message/InboxSessionPaginationPolicy.kt` | `Features/Message/InboxSessionPaginationPolicy.swift` | 私信会话 key/排序去重/已读回执/游标推进与分页合并 |
| `message/InboxUserInfoResolver.kt` | `Features/Message/InboxUserInfoResolver.swift` | 私信会话用户信息展示/拉取判定/缺失 mid 选择与合并 |
| `message/InboxViewModel.kt` | `Features/Message/InboxViewModelPolicy.swift` | 消息收件箱状态（私信会话列表、未读汇总、IM 菜单项、账号隔离与已读本地扣减） |
| `message/MessageActionDialog.kt` | `Features/Message/MessageActionDialogPolicy.swift` | 消息操作弹窗（点击操作先关闭再执行；鼠标右键/触屏长按/手写笔次键唤出） |
| `message/MessageAppScaffold.kt` | `Features/Message/MessageAppScaffoldPolicy.swift` | 消息页复用根容器静态壁纸与内容合成，不在列表内创建第二套媒体渲染器 |
| `message/MessageAuxiliaryPages.kt` | `Features/Message/MessageAuxiliaryPagesPolicy.swift` | 消息辅助页（4 类页标题、按 mid 去重合并、每页 50 条 hasMore 与默认错误文案） |
| `message/MessageCenterPolicy.kt` | `Features/Message/MessageCenterLogicPolicy.swift` | 消息中心（4 顶部入口、7 分类与 apiSessionType、私信/总未读求和与分类未读映射） |
| `message/MessageCenterScreen.kt` | `Features/Message/MessageCenterScreenSpecPolicy.swift` | 消息中心导航壳（Inbox/Conversation NavKey、竖向 1 分区、紧凑高或桌面姿态横向压 1、单栏开独立窗口双栏复用详情、退出复位可见性） |
| `message/MessageGlassSurface.kt` | `Features/Message/MessageGlassSurfaceMetricsPolicy.swift` | 消息玻璃气泡（动态着色+壁纸门控、y 分数钳制 0.5、2% 屏高量化与暗亮 0.25/0.40 边框） |
| `message/MessageGlassSurfacePolicy.kt` | `Features/Message/MessageGlassSurfacePolicy.swift` | 消息气泡/分享卡片最大宽度、玻璃 Y 比例与回退颜色 |
| `message/MessagePreviewParser.kt` | `Features/Message/MessagePreviewParser.swift` | 私信会话预览/分享卡/视频卡/专栏卡 JSON 解析与 BV 规范化（配合 BiliIdUtils av2bv/bv2av） |
| `message/MessageUserInfoLoader.kt` | `Features/Message/MessageUserInfoLoader.swift` | 收件箱/分享会话选择器共享用户资料补全、账号隔离 LRU 缓存与并发请求合并 |
| `message/feed/AtMeScreen.kt` | `Features/Message/AtMeScreenPolicy.swift` | @我的消息流（游标与 isEnd 分页、刷新/加载更多/操作忙碌状态与错误文案） |
| `message/feed/LikeDetailScreen.kt` | `Features/Message/LikeDetailScreenPolicy.swift` | 点赞详情页（按账号作用域加载、下拉刷新、列表空态、错误重试与返回） |
| `message/feed/LikeMeScreen.kt` | `Features/Message/LikeMeScreenPolicy.swift` | 赞我的消息流（双列表、按 id 去重合并、游标/isEnd 分页与刷新状态） |
| `message/feed/MessageFeedCommon.kt` | `Features/Message/MessageFeedCommonPolicy.swift` | 消息动态流公共组件（头像/标题/时间/摘要、骨架与空态、未读标记与相对时间文案） |
| `message/feed/ReplyMeScreen.kt` | `Features/Message/ReplyMeScreenPolicy.swift` | 回复我的消息流（游标/isEnd 分页、刷新/加载更多状态、错误文案与账号切换重置） |
| `message/feed/SystemNoticeContentPolicy.kt` | `Features/Message/SystemNoticeContentPolicy.swift` | 系统通知内容 `#{label}{link}` 标记与纯文本链接分段解析 |
| `message/feed/SystemNoticeScreen.kt` | `Features/Message/SystemNoticeScreenPolicy.swift` | 系统通知流（首条 cursor 回写已读、末条 cursor 续页、刷新/加载错误文案与移除单项） |
| `message/notification/MessageNotificationBootReceiver.kt` | `Features/Message/MessageNotificationBootReceiverPolicy.swift` | 开机广播恢复通知（仅 BOOT_COMPLETED；按设置同步并视条件启动常驻服务） |
| `message/notification/MessageNotificationChecker.kt` | `Features/Message/MessageNotificationCheckerPolicy.swift` | 消息通知轮询（动态类型/空 id 跳过、置顶不计、分页 offset 不推进报错与仅 IO 重试） |
| `message/notification/MessageNotificationNotifier.kt` | `Features/Message/MessageNotificationNotifierPolicy.swift` | 消息通知（仅注册消息/服务两条渠道；通知带跳转路由；去重通知 ID；无权限不发送） |
| `message/notification/MessageNotificationPolicy.kt` | `Features/Message/MessageNotificationPolicy.swift` | 通知轮询节奏、私信会话过滤、已见列表有界合并、动态 ID 比较与近期检查跳过 |
| `message/notification/MessageNotificationProcess.kt` | `Features/Message/MessageNotificationProcessPolicy.swift` | 应用私有进程后缀与轻量服务进程判定 |
| `message/notification/MessageNotificationService.kt` | `Features/Message/MessageNotificationServicePolicy.swift` | 消息通知常驻服务（通知 5100/停止动作、前台失败回退、API34 特殊用途类型、轮询唤醒条件与停止门控） |
| `message/notification/MessageNotificationSettingsStore.kt` | `Features/Settings/MessageNotificationSettingsStorePolicy.swift` | 消息通知设置（12 键与 11 默认值、旧 msg_center 一次性迁移到 5 细分类并删除、未知模式回退省电） |
| `message/notification/MessageNotificationStateStore.kt` | `Features/Message/MessageNotificationStateStore.swift` | 账号通知基线模型与 JSON 持久化（UserDefaults 版等效 DataStore） |
| `message/notification/MessageNotificationSync.kt` | `Features/Message/MessageNotificationSyncPolicy.swift` | 消息通知同步决策（关闭清空/仅常驻无权限停服务/启动前台服务） |
| `message/notification/MessageNotificationTransaction.kt` | `Features/Message/MessageNotificationTransactionPolicy.swift` | 跨进程通知检查锁文件、互斥重试间隔与取消门控 |
| `message/notification/MessageNotificationWorker.kt` | `Features/Message/MessageNotificationSchedulerPolicy.swift` | 后台消息检查策略（成功/重试/异常吞掉、周期任务唯一名/网络约束/低电量约束） |
| `nearby/NearbyConnectionFailure.kt` | `Features/Live/NearbyConnectionFailurePolicy.swift` | 附近设备连接失败分类文案（只输出已知分类，不回显异常文本/配对码/令牌/证书） |
| `nearby/NearbyDevicesPanel.kt` | `Features/Discover/NearbyDevicesPanelPolicy.swift` | 附近设备面板（在线设备/传输/飞行卡片与空态/浮层判定） |
| `nearby/NearbyDiscovery.kt` | `Features/Discover/NearbyDiscoveryPolicy.swift` | 附近设备 NSD 发现（仅提供候选地址、连接时校验 TLS 身份、世代队列逐个解析、关闭停止） |
| `nearby/NearbyDuplexConnection.kt` | `Features/Discover/NearbyDuplexConnectionPolicy.swift` | 附近设备双工连接（单一 TLS 流双向请求、读循环不等待确认、写互斥、超时与关闭清理） |
| `nearby/NearbyFlightMotion.kt` | `Features/Discover/NearbyFlightMotionPolicy.swift` | 附近接力飞行过渡（起终点矩形插值、飞行进度、SDK 31 模糊与玻璃圆角） |
| `nearby/NearbyGlassSurface.kt` | `Features/Discover/NearbyGlassSurfacePolicy.swift` | 附近设备接力浮层玻璃材质（严格跟随弹窗玻璃开关而非全局液态玻璃；低预算与降动效降级） |
| `nearby/NearbyHandoffFeatureGate.kt` | `Features/Live/NearbyHandoffFeatureGate.swift` | 设备接力功能总开关 |
| `nearby/NearbyHandoffHost.kt` | `Features/Discover/NearbyHandoffHostPolicy.swift` | 附近接力宿主（飞行条 incoming 判定与顶栏入口/在线点/浮层门控） |
| `nearby/NearbyHandoffRuntime.kt` | `Features/Discover/NearbyHandoffRuntimePolicy.swift` | 附近设备接力运行时（Android 37+ 本地网络权限、应用级单会话、持久化开关与连接数状态） |
| `nearby/NearbyIdentity.kt` | `Features/Live/NearbyIdentityPolicy.swift` | 设备独立 EC 身份参数、配对码指纹与证书信任校验 |
| `nearby/NearbyPlaybackBridge.kt` | `Features/Discover/NearbyPlaybackBridgePolicy.swift` | 设备接力队列窗口（最多 24 条/前留 6 条历史、标题 120 与 UP 48 截断、番剧/视频匹配规则） |
| `nearby/NearbyPlaybackProgress.kt` | `Features/Live/NearbyPlaybackProgressPolicy.swift` | 对端播放进度合理区间、按时间戳估算进度、时长格式与确定性主叫方向 |
| `nearby/NearbyProtocol.kt` | `Features/Discover/NearbyProtocolPolicy.swift` | 设备接力协议常量（_bilipai._tcp.、端口 39327、版本 3、媒体类型与设备形态） |
| `nearby/NearbyQrPairing.kt` | `Features/Discover/NearbyQrPairingPolicy.swift` | 附近设备二维码配对（载荷名/类型/端口/主机/PIN 与有效期；复制、关闭与方形二维码） |
| `nearby/NearbyReceiveStageOverlay.kt` | `Features/Discover/NearbyReceiveStageOverlayPolicy.swift` | 接力接收舞台（仅上滑推回拒绝触发门控与三态退出枚举） |
| `nearby/NearbyRemotePlaybackBanner.kt` | `Features/Discover/NearbyRemotePlaybackBannerPolicy.swift` | 附近远端播放浮条（跳秒 1000/speed 钳制 400..1000ms、5 类浮条 key 与设备/媒体图标语义） |
| `nearby/NearbySendStageOverlay.kt` | `Features/Discover/NearbySendStageOverlayPolicy.swift` | 接力发送舞台（0.62 柔和区橡皮筋、甩动触发、210..310ms 收束、360ms 按钮蓄力与 7% 胶囊回弹） |
| `nearby/NearbySession.kt` | `Features/Discover/NearbySessionPolicy.swift` | 附近接力会话（设备名换行转空格/trim/24 字截断、nearby_trusted_devices_v1 偏好与默认型号 40 字） |
| `nearby/NearbySocketLifecycle.kt` | `Features/Live/NearbySocketLifecycle.swift` | 阻塞式 TLS 读写不响应协程取消时同步关闭套接字解除阻塞 |
| `nearby/NearbyTlsKeyManager.kt` | `Features/Live/NearbyTlsKeyManagerPolicy.swift` | 普通 Socket/SSLEngine 选择同一设备身份别名（算法名或 算法_ 前缀） |
| `onboarding/FirstLaunchSetupPolicy.kt` | `Features/Onboarding/FirstLaunchSetupFlowPolicy.swift` | 首次引导流程（4 步骤与 API33+ 玻璃、API31+ 动态取色、前后跳转、草稿归一、暗色/背景/Mockup 动效与翻页 0.05/0.52 公式） |
| `onboarding/FirstLaunchSetupScreen.kt` | `Features/Onboarding/FirstLaunchSetupScreenPolicy.swift` | 首次启动配置页（分页索引与边界、下一步/上一步/完成判定、减动效 crossfade 替代滑动、步骤键含玻璃条件、30/31 动态取色门槛、草稿字段选项值与底部按钮 40/48dp） |
| `onboarding/FirstLaunchSetupStages.kt` | `Features/Onboarding/FirstLaunchSetupStagesPolicy.swift` | 首次引导阶段（玻璃预览 4 项、主题模式顺序与 5 个引导步骤） |
| `onboarding/FirstLaunchSetupStore.kt` | `Features/Onboarding/FirstLaunchSetupStore.swift` | 首次启动主题/材质设置流程持久化 |
| `onboarding/OnboardingBottomSheet.kt` | `Features/Onboarding/OnboardingBottomSheetPolicy.swift` | 引导底部弹层（3 页轮播 欢迎/外观/播放、遮罩关闭与首末页标记） |
| `onboarding/OnboardingHeroIconPolicy.kt` | `Features/Onboarding/OnboardingHeroIconPolicy.swift` | 引导页主图标 key 归一化、默认回退与缩放 |
| `onboarding/OnboardingMotionPolicy.kt` | `Features/Onboarding/OnboardingMotionPolicy.swift` | 引导页分页/浮动/光晕/卡片动效规格与减少动态效果模式 |
| `onboarding/OnboardingScreen.kt` | `Features/Onboarding/OnboardingScreenPolicy.swift` | 引导页六页主题与导航（跳过/返回/最后一页完成、底部导航栏内边距与动效降级） |
| `onboarding/OnboardingSettingsGuidePolicy.kt` | `Features/Onboarding/OnboardingSettingsGuidePolicy.swift` | 首次引导三套设置预设与摘要 |
| `onboarding/UserAgreementPolicy.kt` | `Features/Onboarding/UserAgreementPolicy.swift` | 使用约定条款、频道链接与全部勾选确认条件 |
| `partition/PartitionScreen.kt` | `Features/Category/PartitionScreenPolicy.swift` | 分区页（21 分区/21 页签、番剧类型映射、侧栏 48/4/3/28/3/20dp 常量与 24 图标映射） |
| `personal/CompletionKeepsakeCardRenderer.kt` | `Features/Profile/CompletionKeepsakeCardRendererPolicy.swift` | 完赛纪念卡渲染（1080 宽、Pictures/BiliPai 保存、yyyy.MM.dd 日期、保存分享复用与取消透传） |
| `personal/CompletionKeepsakePolicy.kt` | `Features/Profile/CompletionKeepsakePolicy.swift` | 完结纪念提示生成、筛选与按月份分组 |
| `personal/CompletionKeepsakeShareSheet.kt` | `Features/Profile/CompletionKeepsakeShareSheetPolicy.swift` | 完赛纪念品分享面板（预览图、保存分享、复制文本、触感与导航栏内边距） |
| `personal/CompletionKeepsakeSheet.kt` | `Features/Profile/CompletionKeepsakeSheetPolicy.swift` | 完结留念弹层（16/10/12/8 间距、96x60 封面 16:10、140 字反思与 3 行、保存 trim 与编辑/结局文案资源键） |
| `personal/CompletionKeepsakeStore.kt` | `Features/Profile/CompletionKeepsakeStore.swift` | 本地完结纪念短评存储（按账号 mid 隔离，最多 120 条） |
| `personal/MealtimeGachaPolicy.kt` | `Features/Profile/MealtimeGachaPolicy.swift` | 下饭随机推荐时长筛选、会话抽取与口味文案 |
| `personal/MealtimeGachaSheet.kt` | `Features/Profile/MealtimeGachaSheetPolicy.swift` | 饭点抽签弹层（默认筛选优先饭点、88dp 阈值与 ±260 拖动限幅、旋转 /48 钳 ±6°、透明度 3.2 衰减下限 0.65、入场 0.94 退场 0.96、16:9 封面与底栏角标） |
| `personal/PersonalCardVideoTransition.kt` | `Features/Profile/PersonalCardVideoTransitionPolicy.swift` | 个人卡片视频转场（源锚点/壳共享边界条件、封面解码宽度钳制、返回落地样式） |
| `personal/PersonalListLayoutPolicy.kt` | `Features/Profile/PersonalListLayoutPolicy.swift` | 个人列表默认列数/宽屏列数/项宽与最小高度 |
| `personal/PersonalMediaCard.kt` | `Features/Profile/PersonalMediaCardPolicy.swift` | 个人媒体卡（封面比例、标题、选中态、多选高亮与操作标签） |
| `plugin/AdFilterInsightPolicy.kt` | `Features/Plugin/AdFilterInsightPolicy.swift` | 广告过滤洞察策略（历史/UP 档案存储名与 120/160 上限、六类过滤原因与本地化标签、记录与摘要结构、最近条数下限 1、自定义关键词合并 TAG_KEYWORD、拉黑 UP 档案名忽略大小写匹配与头像/mid 回退、已知 UP 档案合并去重、记录头像按 mid 优先回退、去重键与追加截断、档案 upsert 上限与空字段补全、解码失败回退空列表） |
| `plugin/AdFilterPlugin.kt` | `Features/Plugin/AdFilterPluginPolicy.swift` | 广告过滤插件策略（预览上限 3 与刷新上限 10、事件时间格式、自定义列表摘要计数/顿号预览/隐藏提示、展开与移除、标签查询更新流容量 1 丢弃最旧、标签规则启用或判定、过滤提示冷却、AdFilterConfig 默认值、低播放量/UP 拉黑/广告/标题党判定、刷新数量钳制） |
| `plugin/Anime4KPlugin.kt` | `Features/Plugin/Anime4KPluginPolicy.swift` | Anime4K 内建插件（开关、锐度滑杆、预设、安装前缺失确认与能力清单） |
| `plugin/BiliPaiFeedFilterPlugin.kt` | `Features/Plugin/BiliPaiFeedFilterPluginPolicy.swift` | 内容过滤插件（30 广告词/29 标题党词、19 项默认配置、弹幕分词去重与分区屏蔽词合并移除） |
| `plugin/CdnAutoConcurrencyController.kt` | `Features/Plugin/CdnAutoConcurrencyController.swift` | CDN 并发线程阶梯自适应（起播加速、低缓冲爬坡、吞吐试验回退与限流保护） |
| `plugin/CdnDashSegmentPrefetcher.kt` | `Features/Plugin/CdnDashSegmentPrefetcherPolicy.swift` | DASH 分片预取（无状态、调用方持有；目标片数随缓冲时长；空候选/0 片跳过） |
| `plugin/CdnFallbackRace.kt` | `Features/Plugin/CdnFallbackRace.swift` | 并发校验候选 CDN，首个通过者胜出并取消其余/超时 |
| `plugin/CdnHeadProbePolicy.kt` | `Features/Plugin/CdnHeadProbePolicy.swift` | CDN 首包探测超时与剩余预算 |
| `plugin/CdnHostSpeedMemory.kt` | `Features/Plugin/CdnHostSpeedMemory.swift` | CDN 节点测速半衰期衰减、匿名网络指纹与持久化快照模型 |
| `plugin/CdnMirrorPoolPolicy.kt` | `Features/Plugin/CdnMirrorPoolPolicy.swift` | CDN 加速模式/并行镜像池/并发预设枚举与存储值解析、线程上限 |
| `plugin/CdnOptimizationPolicy.kt` | `Features/Plugin/CdnOptimizationPolicy.swift` | CDN 字节范围/候选排序/风险判定/缓存键与 DASH MPD BaseURL 重绑 |
| `plugin/CdnPlaybackDataSource.kt` | `Features/Plugin/CdnPlaybackDataSourcePolicy.swift` | CDN 播放数据源（有限/增强探测走并行、失败回退上游、Akamai 顺序 Range 与后台/蜂窝门控） |
| `plugin/CdnRangeRequest.kt` | `Features/Plugin/CdnRangeRequestPolicy.swift` | CDN Range 样本模型、范围合法性/响应校验、超时解析与失败恢复决策 |
| `plugin/CdnRegionPlugin.kt` | `Features/Plugin/CdnRegionPluginPolicy.swift` | CDN 区域插件（32KiB 探测、64 健康主机上限、10min 会话 TTL、目录过滤去重与缓存字段） |
| `plugin/CdnRegionPolicy.kt` | `Features/Plugin/CdnRegionPolicy.swift` | CDN 地区策略（20 个线路主机映射、城市/省份/国家/海外区域选择、自定义规则空值与正则校验） |
| `plugin/CdnSpeedTest.kt` | `Features/Plugin/CdnSpeedTestPolicy.swift` | CDN 测速（示例视频采样 512KB、30 分钟结果 TTL、单测互斥与偏好应用比较） |
| `plugin/CdnTransferControls.kt` | `Features/Plugin/CdnTransferControls.swift` | CDN 传输插件宿主控制（并行下载开关/加速模式/镜像池/并发/蜂窝网络许可） |
| `plugin/CdnTransferPanel.kt` | `Features/Plugin/CdnTransferPanelPolicy.swift` | CDN 加速面板（活跃/缓冲/吞吐聚合、30s 缓冲进度、Mbps/MiB 格式化与冷却节点标记） |
| `plugin/CdnTransferPolicy.kt` | `Features/Plugin/CdnTransferPolicy.swift` | CDN 区间解析/分段/自适应切片/对冲判定与健康度衰减 |
| `plugin/CdnTransferRuntime.kt` | `Features/Plugin/CdnTransferRuntimePolicy.swift` | CDN 传输运行时快照（节点活跃/封禁/冷却统计、回退续传救援计数、并行与连接数聚合） |
| `plugin/ContentFilterHistoryPreference.kt` | `Features/Plugin/ContentFilterHistoryPreferencePolicy.swift` | 已过滤内容历史入口标题/副标题/路由与导航容器跳转语义 |
| `plugin/ContentFilterPreferences.kt` | `Features/Plugin/ContentFilterPreferencesPolicy.swift` | 共享内容过滤偏好（首页/直播/搜索/评论作用域规则计数、保存确认、清空与摘要文案） |
| `plugin/DanmakuEnhancePlugin.kt` | `Features/Plugin/DanmakuEnhancePluginPolicy.swift` | 弹幕增强插件策略（插件 id/版本 1.1.1/入口类/三项能力、配置默认 启用屏蔽/高亮、屏蔽关键词 剧透/前方高能、高亮关键词 【/】/同传/翻译、关键词切分去重、用户屏蔽相等/前缀/包含匹配、过滤与高亮入口门控、高亮样式金色 0xFFFFD700/背景 0x80000000/加粗/缩放 1.05、旧关键词迁移清空写回、统一弹幕过滤开关、本地化名称/描述/作者键） |
| `plugin/EyeProtectionOverlay.kt` | `Features/Plugin/EyeProtectionOverlayPolicy.swift` | 护眼遮罩（启用或预览门控、播放削弱、夜间归零、420ms 插值、0.004 阈值、暖色渐变 1.12/0.38/0.45/0.72 与弹层 56/28/0.14/6dp） |
| `plugin/EyeProtectionPlugin.kt` | `Features/Plugin/EyeProtectionPluginPolicy.swift` | 护眼提醒内建插件（提醒开关、间隔 5..120 分钟、3s 冷却、效果提示与下次提醒延迟） |
| `plugin/EyeProtectionPolicy.kt` | `Features/Plugin/EyeProtectionPolicy.swift` | 护眼定时窗口（跨午夜）、渐变进度、休息提醒、视觉状态、遮罩透明度与状态文案 |
| `plugin/EyeProtectionSettings.kt` | `Features/Plugin/EyeProtectionSettingsPolicy.swift` | 护眼设置页快照（启用/夜间/强制/时段、亮度暖色百分比、使用分钟与下次提醒摘要） |
| `plugin/GamepadControlPlugin.kt` | `Features/Plugin/GamepadControlPluginPolicy.swift` | 多型号手柄全局操控插件（Xbox/PS/Switch/通用、隐藏键位显示、虚拟光标、自定义映射与配置互斥） |
| `plugin/GamepadControlSettings.kt` | `Features/Settings/GamepadControlSettingsPolicy.swift` | 插件中心复用「设置 → 手柄控制」完整设置体，主开关由设置页统一管理 |
| `plugin/GamepadOverlayHost.kt` | `Features/Plugin/GamepadOverlayHostPolicy.swift` | 手柄键位提示浮层（连接时显示、虚拟光标位置钳制、按键提示与导航栏内边距） |
| `plugin/HomeFeedAnonymizerPlugin.kt` | `Features/Plugin/HomeFeedAnonymizerPluginPolicy.swift` | 首页匿名化插件（隐藏 UP 主名称/头像、占位替换、开关与说明） |
| `plugin/LocalSponsorCommunityBackup.kt` | `Features/Plugin/LocalSponsorCommunityBackupPolicy.swift` | 空降助手社区备份库（sponsor_block_community.db、segments 表字段、BV 号正则与 UUID 去重导入） |
| `plugin/LocalSponsorDetector.kt` | `Features/Plugin/LocalSponsorDetectorPolicy.swift` | 本地空降检测（时间戳解析、5 类标签、评论 ±4s 聚类共识与 0.85/0.72/0.70 置信度 POI 标记） |
| `plugin/LocalSponsorStore.kt` | `Features/Plugin/LocalSponsorStorePolicy.swift` | 本地 SponsorBlock 片段指纹、UP 规则生成片头/片尾段与库容量归一化 |
| `plugin/PluginEffectHintHost.kt` | `Features/Plugin/PluginEffectHintHostPolicy.swift` | 插件生效提示条（效果类型图标映射、自动消失、上下滑入淡出、安全区与最大宽度） |
| `plugin/PluginEntryIcons.kt` | `Features/Plugin/PluginEntryIconsPolicy.swift` | 插件入口矢量图标规格（SponsorBlock 降落伞 / 内容过滤卡片，24dp、1.75 描边） |
| `plugin/QuickContentFilterOverlay.kt` | `Features/Plugin/QuickContentFilterOverlayPolicy.swift` | 快速内容屏蔽（5000ms 反馈胶囊与公告分支、460dp 卡片与 4/6/6/6 内边距、三匹配模式关键词格式化（= 与 regex: 与 + 前缀）、去重与可执行条件） |
| `plugin/QuickContentFilterPolicy.kt` | `Features/Plugin/QuickContentFilterPolicy.swift` | 快捷内容过滤目标/动态类型快捷项与候选关键词提取 |
| `plugin/SponsorBlockCidReplacement.kt` | `Features/Plugin/SponsorBlockCidReplacementPolicy.swift` | SponsorBlock CID 替换候选（单 P、时长匹配、非互动视频）与配置允许条件 |
| `plugin/SponsorBlockCommunityPolicy.kt` | `Features/Plugin/SponsorBlockCommunityPolicy.swift` | 分类行为/说明/颜色/允许动作、服务器 URL 规范化、用户 ID 校验与数据源模式（配合 SponsorBlockModels.swift） |
| `plugin/SponsorBlockCommunityUserDialog.kt` | `Features/Plugin/SponsorBlockCommunityUserDialogPolicy.swift` | SponsorBlock 社区用户弹窗（用户名与分段、复制用户名、投票加载提交与错误态） |
| `plugin/SponsorBlockConfigStore.kt` | `Features/Plugin/SponsorBlockConfigPolicy.swift` | 播放/Feed 徽标配置启用门控、加载归一化与身份合并决策 |
| `plugin/SponsorBlockDailySummaryWorker.kt` | `Features/Plugin/SponsorBlockDailySummaryPolicy.swift` | SponsorBlock 每日摘要后台任务（配置缺失直接成功；记录为空不通知；唯一周期任务名与通知 ID） |
| `plugin/SponsorBlockInsightPolicy.kt` | `Features/Plugin/SponsorBlockInsightPolicy.swift` | 空降助手跳过记录/统计摘要/时段排行/分享文本/时间与节省时长格式化 |
| `plugin/SponsorBlockInsightSection.kt` | `Features/Plugin/SponsorBlockInsightSectionPolicy.swift` | 空降洞察面板（周期跳过率 0.08 下限钳制与记录 yyyy-MM-dd HH:mm:ss 时间格式） |
| `plugin/SponsorBlockPlaybackSession.kt` | `Features/Plugin/SponsorBlockPlaybackSessionPolicy.swift` | 空降播放会话（加载重置与跳过历史清空、LOCAL_ONLY 不请求远端、本地变更触发刷新） |
| `plugin/SponsorBlockPlugin.kt` | `Features/Plugin/SponsorBlockPluginPolicy.swift` | 空降助手（片段规范化、标记过滤、源优先级合并与 4s/3s·40% 重叠仲裁、回看重置与配置规范化） |
| `plugin/SponsorBlockServerDialog.kt` | `Features/Plugin/SponsorBlockServerDialogPolicy.swift` | 空降服务器选择（主备自定义判定、官方节点合并、镜像过滤、延迟排序取前 3 与节点元信息） |
| `plugin/SponsorBlockWrappedDialog.kt` | `Features/Plugin/SponsorBlockWrappedDialogPolicy.swift` | 空降助手年度总结（+500ms 四舍五入 d/h/m/s 时长、BV/av 链接校验与状态枚举） |
| `plugin/SponsorFeedBadge.kt` | `Features/Plugin/SponsorFeedBadgePolicy.swift` | 首页 SponsorBlock 标记（启用与分类过滤、页面可见才查询、缓存键与徽标标签） |
| `plugin/SubscriptionFeedPlugin.kt` | `Features/Plugin/SubscriptionFeedPluginPolicy.swift` | 订阅源插件（SUBSCRIPTION_FEED v1.0.0 能力清单、BOM/UTF-16/UTF-8 解码与 OPML/单行 URL 判定） |
| `plugin/TodayWatchControls.kt` | `Features/Live/TodayWatchControls.swift` | 今日推荐插件宿主侧配置控制（模式/折叠/推荐策略） |
| `plugin/TodayWatchPlugin.kt` | `Features/Plugin/TodayWatchPluginPolicy.swift` | 今日推荐插件配置（RELAX/LEARN、LOCAL/EXPANDED、BALANCED 与 5/20/6/80 上限、1.38 瀑布指数） |
| `plugin/TodayWatchTasteInsightPolicy.kt` | `Features/Home/TodayWatchTasteInsightPolicy.swift` | 今日推荐口味洞察：偏好 UP Top5、负反馈关键词/UP 与最近不感兴趣视频 |
| `plugin/VideoTagFilter.kt` | `Features/Plugin/VideoTagFilterPolicy.swift` | 视频标签关键词归一化/匹配、限流错误判定、缓存 TTL 与失败/限流退避冷却 |
| `plugin/bpx/BpxActionMenus.kt` | `Features/Plugin/BpxActionMenusPolicy.swift` | BPX 操作菜单（复制源码/链接、浏览器打开、查看日志、恢复前台刷新与复制提示） |
| `plugin/bpx/BpxComposerPanelContent.kt` | `Features/Plugin/BpxComposerPanelContentPolicy.swift` | BPX 输入面板（预览>选项>贴纸错误>键盘优先级与加载贴纸时选项禁用） |
| `plugin/bpx/BpxDiagnosticsSheet.kt` | `Features/Plugin/BpxDiagnosticsSheetPolicy.swift` | BPX 诊断面板（执行记录/日志两 Tab、DEBUG..ERROR 筛选、86% 屏高与 HH:mm:ss.SSS） |
| `plugin/bpx/BpxInstallAuditSheet.kt` | `Features/Plugin/BpxInstallAuditSheetPolicy.swift` | BPX 安装审计面板（来源中文标签与 13 类挂载槽位/菜单目标名称说明对） |
| `plugin/bpx/BpxManagedAiBlock.kt` | `Features/Plugin/BpxManagedAiBlockPolicy.swift` | BPX 托管 AI 摘要块（默认 180s 区间、时间标签、9 种拒绝原因文案与授权校验） |
| `plugin/bpx/BpxPlayerControlHost.kt` | `Features/Plugin/BpxPlayerControlHostPolicy.swift` | BPX 播放器控制宿主（仅启用中的 v2 js player.control 扩展；按扩展冷却、派发节流与结果消息） |
| `plugin/bpx/BpxSettingsRenderer.kt` | `Features/Plugin/BpxSettingsRendererPolicy.swift` | BPX 声明式设置项渲染（10 种字段类型识别、secret 掩码、保存门控与未知类型收集） |
| `plugin/bpx/BpxSheetBlocks.kt` | `Features/Plugin/BpxSheetBlocksPolicy.swift` | BPX 面板块（表单字段默认值、switch false、select 取首项、提交载荷与加载门控） |
| `plugin/bpx/BpxSourceAuditSheet.kt` | `Features/Plugin/BpxSourceAuditSheetPolicy.swift` | BPX 源码审计面板（源码行展示、高亮行校验、复制源码、横向滚动与可见行范围） |
| `plugin/bpx/BpxSourceSheets.kt` | `Features/Plugin/BpxSourceSheetsPolicy.swift` | BPX 频道/搜索源入口（暂停为空、js/v2/channel.feed 过滤与 priority 降序） |
| `plugin/bpx/BpxVideoDetailSlots.kt` | `Features/Plugin/BpxVideoDetailSlotsPolicy.swift` | BPX 详情槽位（回调 12 轮上限、mm:ss 秒标签、三级标题 17/16/15sp 与四类行内 Markdown 正则） |
| `plugin/bpx/BpxWorkshopComponents.kt` | `Features/Plugin/BpxWorkshopComponentsPolicy.swift` | BPX 扩展工坊（14 槽位筛选中文标签、去重以 · 连接与安全模式横幅门控） |
| `plugin/bpx/PluginActivitySheet.kt` | `Features/Plugin/PluginActivitySheetPolicy.swift` | 插件活动记录 Sheet（监听生命周期日志事件流、中等时间格式、空记录空态） |
| `plugin/dlna/DlnaCastPlugin.kt` | `Features/Plugin/DlnaCastPluginPolicy.swift` | DLNA 投屏内建插件（SSDP 发现、广告优先级、可见设备过滤、Android 37+ 本地网络要求） |
| `plugin/dlna/DlnaCastRoutePolicy.kt` | `Features/Plugin/DlnaCastRoutePolicy.swift` | DLNA SSDP 设备转路由、路由快照与 ssdp: 选择解析 |
| `plugin/googlecast/CastOptionsProvider.kt` | `Features/Plugin/CastReceiverPolicy.swift` | Google Cast 默认媒体接收器 ID、OptionsProvider 类名与无额外会话提供者 |
| `plugin/googlecast/GoogleCastMediaLoader.kt` | `Features/Plugin/GoogleCastMediaLoaderPolicy.swift` | 投屏媒体元数据与加载请求（默认标题 BiliPai Video、会话等待 10s 100ms 轮询、默认 video/mp4） |
| `plugin/googlecast/GoogleCastPlaybackController.kt` | `Features/Plugin/GoogleCastPlaybackControllerPolicy.swift` | 投屏播放状态轮询（500ms 一次、远端媒体缺失宽限 10s 共 20 次；无远端客户端即停） |
| `plugin/googlecast/GoogleCastPlugin.kt` | `Features/Plugin/GoogleCastPluginPolicy.swift` | Google Cast 内建插件（Android 37+ 本地网络发现要求；能力清单与投屏描述） |
| `plugin/googlecast/GoogleCastRouteManager.kt` | `Features/Plugin/GoogleCastRouteManagerPolicy.swift` | Google Cast 路由发现（8000ms 扫描窗、API≥37 局域网权限门控、路由映射与 A2DP/默认标记、routeId 去重） |
| `plugin/googlecast/GoogleCastRoutePolicy.kt` | `Features/Plugin/GoogleCastRoutePolicy.swift` | 过滤默认/蓝牙/不支持投屏路由并生成插件路由（空名称回退 Unknown Device） |
| `plugin/googlecast/Media3CastPlaybackController.kt` | `Features/Plugin/Media3CastPlaybackControllerPolicy.swift` | Media3 Cast 播放控制（本地/远端切换、CastPlayer 会话可用性、媒体元数据与错误回退） |
| `plugin/js/BiliPaiJsLayoutPresetStore.kt` | `Features/Plugin/BiliPaiJsLayoutPresetStore.swift` | .bplayout 布局预设解析校验/编码/UserDefaults 存取 |
| `plugin/js/BiliPaiJsPluginContentScreen.kt` | `Features/Plugin/BiliPaiJsPluginContentScreenPolicy.swift` | BiliPai JS 插件内容页（2 列网格/2..4 双指缩放、分页起始 1/0、参数优先级与 js_param_ 偏好键） |
| `plugin/js/ExternalMediaDanmaku.kt` | `Features/Plugin/ExternalMediaDanmaku.swift` | JS 插件弹幕条目映射与颜色解析 |
| `plugin/js/ExternalMediaPlayerScreen.kt` | `Features/Plugin/ExternalMediaPlayerScreenPolicy.swift` | 外部播放器画面（媒体源组装与音轨合并、外挂字幕默认轨、错误浮层与备用线路） |
| `privacy/PrivacyAuthenticationPolicy.kt` | `Features/Settings/PrivacyAuthenticationPolicy.swift` | 隐私认证原因/请求结果与受保护导航路由集合判定 |
| `privacy/PrivacyAuthenticationPrompt.kt` | `Features/Settings/PrivacyAuthenticationPromptPolicy.swift` | 隐私解锁（API 28..29 走系统凭据、取消类错误码统一文案、两种原因不可用提示与凭据确认结果） |
| `profile/AccountLedgerPolicy.kt` | `Features/Profile/AccountLedgerPolicy.swift` | 硬币/经验明细类型标题与增减量 Decimal 格式化 |
| `profile/AccountLedgerScreen.kt` | `Features/Profile/AccountLedgerScreenPolicy.swift` | 账号明细页（选中项随 mid/generation/初始类型重建、身份不匹配回退空状态、身份一致自动加载与刷新按钮门控） |
| `profile/AccountLedgerViewModel.kt` | `Features/Profile/AccountLedgerViewModelPolicy.swift` | 账号明细（分栏状态、按 kind section 读写、四条件加载门控、成功替换/失败回退文案） |
| `profile/AccountPurposeGlassDialog.kt` | `Features/Profile/AccountPurposeGlassDialogPolicy.swift` | 账号入口玻璃弹层锚点（各入口发布自身触发器快照，不可用回退原生弹层） |
| `profile/HomeWallpaperAdjustmentSheet.kt` | `Features/Profile/HomeWallpaperAdjustmentSheetPolicy.swift` | 首页壁纸调整面板（双指缩放平移、范围钳制、可读性采样与手势结束后应用） |
| `profile/OfficialWallpaperSelectionPolicy.kt` | `Features/Profile/OfficialWallpaperSelectionPolicy.swift` | 官方壁纸缩略图/详情图 URL 选择与归一化 |
| `profile/OfficialWallpaperSheet.kt` | `Features/Profile/OfficialWallpaperSheetPolicy.swift` | 官方壁纸面板（// 补 https:、http:// 升级 https:// 且不附加缩放后缀） |
| `profile/ProfileAccountHeader.kt` | `Features/Profile/ProfileAccountHeaderPolicy.swift` | 个人主页顶图解析（图片集合非空优先；否则日/夜间图按主题选择） |
| `profile/ProfileAccountRepository.kt` | `Features/Profile/ProfileAccountRepositoryPolicy.swift` | 账号资料字段提交（昵称/性别/生日映射、账号切换与未登录校验、头像上传与错误提示） |
| `profile/ProfileAvatarEffect.kt` | `Features/Profile/ProfileAvatarEffectPolicy.swift` | 个人页头像融合动效（随滚动收缩、窗口坐标锚定、透明度描边、动效与无障碍降级） |
| `profile/ProfileAvatarEntrance.kt` | `Features/Profile/ProfileAvatarEntrancePolicy.swift` | 头像入场缩放（一次性播放；组件动效开、未降低动效、页面活跃、生命周期恢复且窗口聚焦） |
| `profile/ProfileAvatarExpansion.kt` | `Features/Profile/ProfileAvatarExpansionPolicy.swift` | 头像下拉展开（嵌套滚动下拉进度、松手弹簧复位、触顶阈值与动效降级） |
| `profile/ProfileBackgroundMotion.kt` | `Features/Profile/ProfileBackgroundMotion.swift` | 个人中心页头背景源高度/可见高度帧计算 |
| `profile/ProfileChromePolicy.kt` | `Features/Profile/ProfileChromePolicy.swift` | 个人中心头图/内容区配色、不透明表面与头图顶栏图标颜色判定 |
| `profile/ProfileDashboardPolicy.kt` | `Features/Profile/ProfileDashboardPolicy.swift` | 等级经验进度计算与默认快捷入口列表 |
| `profile/ProfileExpandedAvatar.kt` | `Features/Profile/ProfileExpandedAvatarPolicy.swift` | 头像大图展开（下拉进度映射、圆角形变、渐进模糊与文字遮罩、嵌套滚动与动效降级） |
| `profile/ProfileFavoriteFolderShortcutPolicy.kt` | `Features/Profile/ProfileFavoriteFolderShortcutPolicy.swift` | 个人空间收藏夹快捷入口筛选/去重/上限 |
| `profile/ProfileFusionImageRequest.kt` | `Features/Profile/ProfileFusionImageRequestPolicy.swift` | 头像融合图片请求全程禁用硬件位图（allowHardware=false） |
| `profile/ProfileHeaderMotion.kt` | `Features/Profile/ProfileHeaderMotionPolicy.swift` | 资料头部展开比例与松手吸附目标（60% 阈值/向上 1000px/s 捷径） |
| `profile/ProfileIdentityHeader.kt` | `Features/Profile/ProfileIdentityHeaderPolicy.swift` | 个人资料头部（昵称/UID 展示与复制文本、滚动折叠比例、文字阴影与触感） |
| `profile/ProfileLayoutPolicy.kt` | `Features/Profile/ProfileLayoutSpecPolicy.swift` | 个人页布局（9 布局 token 与 4 卡片 token、0.92 宽屏缩放、800/900/1000 参考屏高、头像/统计公式与平板视差/列数/侧栏宽） |
| `profile/ProfileLedgerNavigation.kt` | `Features/Profile/ProfileLedgerNavigationPolicy.swift` | 个人中心明细/评论入口菜单动作（按可用回调动态生成） |
| `profile/ProfileLoadingSkeleton.kt` | `Features/Profile/ProfileLoadingSkeletonPolicy.swift` | 个人页加载骨架（状态栏/导航栏内边距、头像圆、昵称条、标签行与投稿网格占位） |
| `profile/ProfilePageLoadEffect.kt` | `Features/Profile/ProfilePageLoadEffectPolicy.swift` | 账号会话刷新世代只在活跃页消费一次；已处理世代跨重挂载保留 |
| `profile/ProfileScreen.kt` | `Features/Profile/ProfileScreenSpecPolicy.swift` | 个人页（未登录才可点登录、壁纸操作列数 2/3 与两行标题条件 360..430、标题拆分前 2 字、混合带 196dp、解码尺寸 720..1440 与高>=1280、模糊或判定、沉浸只取顶图、固定顶栏渐隐 120px 与遮罩公式、状态栏浅色判定、历史入口按底栏页签、皮肤图分栏优先方形、视频循环模式） |
| `profile/ProfileSkinVideoView.kt` | `Features/Profile/ProfileSkinVideoViewPolicy.swift` | 个人页皮肤视频 TextureView 裁剪（非不透明/不可聚焦/不可点击，按比例裁剪纹理） |
| `profile/ProfileSpacePolicy.kt` | `Features/Profile/ProfileSpaceTabPolicy.swift` | 用户空间页签（5 页签、0.24/0.18/0.72 玻璃透明度、12/28/14/24/40dp 面板、70 字签名与 IP 属地清洗） |
| `profile/ProfileSpaceTabsHost.kt` | `Features/Profile/ProfileSpaceTabsHostPolicy.swift` | 个人页 Tab 锚点同轮测量复用（标签先测量、分页后测量、布局变化触发玻璃主栏重放） |
| `profile/ProfileViewModel.kt` | `Features/Profile/ProfileViewModelPolicy.swift` | 个人空间 ViewModel（并发限制 3、未知主机/超时错误映射、账号切换刷新与加载键、追番收藏夹联动、动态删除、壁纸目录与变换、五类页签与计数增减） |
| `profile/SplashWallpaperPickerSheet.kt` | `Features/Profile/SplashWallpaperPickerSheetPolicy.swift` | 开屏壁纸选择（SPLASH/HOME/HOME_DARK 三目标、主页目标判定与选中保存门控） |
| `profile/SplashWallpaperPreviewPolicy.kt` | `Features/Profile/SplashWallpaperPreviewPolicy.swift` | 开屏壁纸预览按设备/窗口匹配或默认平板 16:10、手机 9:18 比例 |
| `profile/SplashWallpaperRandomPoolPolicy.kt` | `Features/Profile/SplashWallpaperRandomPoolPolicy.swift` | 开屏壁纸 URL 协议归一化、用户选择 URI 判断与去重可见池 |
| `profile/WallpaperAdjustmentSheet.kt` | `Features/Detail/WallpaperAdjustmentSheetPolicy.swift` | 个人页壁纸调整面板（形态 Tab 与可调整门控） |
| `profile/WallpaperImageImport.kt` | `Features/Profile/WallpaperImageImportPolicy.swift` | 壁纸图片导入（授权期内复制、解码 MIME 定扩展名、宽高校验、失败清理半成品） |
| `screenshot/AppScreenshotCapture.kt` | `Features/Screenshot/AppScreenshotCapturePolicy.swift` | 应用内截图保存（固定相册相对路径、截图失败与保存失败区分、时间戳命名） |
| `screenshot/AppScreenshotGestureBlockState.kt` | `Features/Screenshot/AppScreenshotGestureBlockState.swift` | 全屏播放器锁定状态阻止截图手势 |
| `screenshot/AppScreenshotGestureDetector.kt` | `Features/Screenshot/AppScreenshotGestureDetectorPolicy.swift` | 应用内截图手势（右上双指长按/三指下滑、96dp 热区与间距、每手势仅触发一次） |
| `screenshot/AppScreenshotPolicy.kt` | `Features/Screenshot/AppScreenshotPolicy.swift` | 应用内截图手势模式、右上角双指长按/三指下滑判定与时间文件名 |
| `screenshot/AppScreenshotRegionOverlay.kt` | `Features/Screenshot/AppScreenshotRegionOverlayPolicy.swift` | 截图选区遮罩（0.34/0.40 黑幕、2dp 虚线 18/10、8 个 4dp 手柄、24dp 命中阈值、保存门控与提示条 0.54 底色） |
| `screenshot/AppScreenshotRegionPolicy.kt` | `Features/Screenshot/AppScreenshotRegionPolicy.swift` | 截图选区归一化、最小尺寸、位图裁剪映射与拖拽手柄调整 |
| `screenshot/AppScreenshotWatermark.kt` | `Features/Screenshot/AppScreenshotWatermarkPolicy.swift` | 截图水印与全局提示（品牌名 BiliPai、提示冷却 1800ms、水印缓存前缀与 24h TTL） |
| `screenshot/GlobalScreenshotPromptOverlay.kt` | `Features/Screenshot/GlobalScreenshotPromptOverlayPolicy.swift` | 全局截图提示浮层（缩略图、分享/保存/关闭、4s 自动消失与安全区） |
| `search/BottomBarSearchPanel.kt` | `Features/Discover/BottomBarSearchPanelPolicy.swift` | 底栏搜索面板（IME 内边距、打开自动聚焦拉键盘、面板高度约束与提交回调） |
| `search/SearchActivity.kt` | `Features/Discover/SearchActivityPolicy.swift` | 显式搜索入口（OCR/外部工具）转发 ACTION_SEARCH 查询并结束当前入口 |
| `search/SearchArticleNavigationPolicy.kt` | `Features/Discover/SearchArticleNavigationPolicy.swift` | 专栏网页 URL 构建、opus 重定向解析、原生专栏/动态目标判定与异步 HEAD 解析 |
| `search/SearchContentFilterProjection.kt` | `Features/Discover/SearchContentFilterProjection.swift` | 搜索分页过滤、可见/原始计数、标签补取与按 bvid 剔除 |
| `search/SearchContentStatePolicy.kt` | `Features/Discover/SearchContentStatePolicy.swift` | 搜索结果正文/页脚/落地分区状态、加载更多条件与隐私模式下不记录搜索历史 |
| `search/SearchEmptyStatePolicy.kt` | `Features/Discover/SearchEmptyStatePolicy.swift` | 搜索空结果原因/文案/主操作与站外视频搜索 URL |
| `search/SearchEntryMotionPolicy.kt` | `Features/Discover/SearchEntryMotionPolicy.swift` | 底栏搜索进入/退出动效规格与减少动态效果分支 |
| `search/SearchHistoryTransfer.kt` | `Features/Discover/SearchHistoryTransferPolicy.swift` | 搜索历史导入导出（剪贴板复制读取、合并去重与上限、确认覆盖与最后错误） |
| `search/SearchLandingUi.kt` | `Features/Discover/SearchLandingUiPolicy.swift` | 搜索落地页（隐藏/显示切换文案、§hl§ 高亮包裹、紧凑操作阈值与列数） |
| `search/SearchMotionBudgetPolicy.kt` | `Features/Discover/SearchMotionBudgetPolicy.swift` | 搜索动效预算、Haze 源/卡片过渡、返回动作与落地页点击保护 |
| `search/SearchPagingSession.kt` | `Features/Discover/SearchPagingPolicy.swift` | 搜索分页键（页码+游标）、下一页推进判定与加载结果构造 |
| `search/SearchResultCardAppearancePolicy.kt` | `Features/Discover/SearchResultCardAppearancePolicy.swift` | 搜索卡片模糊开关、视频卡片与结果卡片玻璃/普通外观参数 |
| `search/SearchResultContainerTransition.kt` | `Features/Discover/SearchResultContainerTransitionPolicy.swift` | 搜索结果卡片共享容器键与可恢复目标（UP/番剧/专栏/动态，序列化字段顺序固定） |
| `search/SearchResultNavigationPolicy.kt` | `Features/Discover/SearchResultNavigationPolicy.swift` | 视频/直播/课程/网页/空间搜索目标解析与课程 URL 解析 |
| `search/SearchResultPageContent.kt` | `Features/Discover/SearchResultPageContentPolicy.swift` | 搜索结果页外观模型（单列/列数、动画与转场门控、返回态标记与内边距合成） |
| `search/SearchResultPageHost.kt` | `Features/Discover/SearchResultPageHostPolicy.swift` | 搜索结果切换加载/空态/列表时保留 Pager 测量用的同一个页面根节点 |
| `search/SearchScreen.kt` | `Features/Discover/SearchScreenPolicy.swift` | 搜索页布局样式（热门区与表头显隐、顶栏布局与 20sp 行高/4dp 内边距、行高与输入高公式、下划线省略前置图标、表头三态配色、模糊与纯色条件、间距 16/12 两套、提交词剪裁、初始词应用、网格判定与项键） |
| `search/SearchScreenState.kt` | `Features/Discover/SearchScreenStatePolicy.swift` | 搜索页状态（23 字段页面壳投影、hasQuery=去空白非空与 10 字段落地页状态模型） |
| `search/SearchSelectionChipColorPolicy.kt` | `Features/Discover/SearchSelectionChipColorPolicy.swift` | 搜索筛选芯片选中实心强调色、未选中 surfaceVariant 半透明（默认 0.6） |
| `search/SearchStateHosts.kt` | `Features/Discover/SearchStateHostsPolicy.swift` | 搜索页结构状态（仅结构变化驱动外壳重组；每个 Pager 页只读自身结果） |
| `search/SearchSuggestPage.kt` | `Features/Discover/SearchSuggestPagePolicy.swift` | 搜索建议页（关键词/UP/PGC 行类型、徽标与 #RRGGBB/#AARRGGBB 颜色解析） |
| `search/SearchTabletLayoutPolicy.kt` | `Features/Discover/SearchTabletLayoutPolicy.swift` | 搜索宽屏内容最大宽度、网格列/卡宽与分栏布局策略 |
| `search/SearchTopBar.kt` | `Features/Discover/SearchTopBarPolicy.swift` | 搜索顶栏输入框（清除按钮端距至少 2dp、4dp 尾部间隙与省略号覆盖层条件） |
| `search/SearchTrendingScreen.kt` | `Features/Discover/SearchTrendingScreenSpecPolicy.swift` | 热搜页（10 项骨架与模糊门控、空列表报错点击刷新、横幅 1125:528、行 18/18 与 78dp 分割线、右侧图标 24x18 与直播角标优先级） |
| `search/SearchTrendingViewModel.kt` | `Features/Discover/SearchTrendingPolicy.swift` | 热搜刷新状态（首屏 loading / 已有内容 refreshing、成功写入与失败文案） |
| `search/SearchUiModels.kt` | `Features/Discover/SearchUiModels.swift` | 搜索热词/联想模型、本地历史与远端联想合并、HTML 标记清理与紧凑计数格式化 |
| `search/SearchVideoFilterPolicy.kt` | `Features/Discover/SearchVideoFilterPolicy.swift` | 搜索视频筛选选项/分区/发布时间范围、时长选择与筛选条/类型标签滚动布局 |
| `search/SearchVideoFilterSheet.kt` | `Features/Discover/SearchVideoFilterSheetPolicy.swift` | 搜索视频筛选（排序条 12dp 水平内边距与 4dp 底部、Miuix 紧凑高度与 40dp 最小高、平板居中判定、排序/时长/日期三组选项与重置） |
| `search/SearchViewModel.kt` | `Features/Discover/SearchViewModelPolicy.swift` | 搜索 ViewModel（提交词去空白、隐私模式不写历史、会话号递增与响应校验、类型/排序/时长键、视频合并键、建议延迟 300ms、错误回退与分页门控） |
| `search/TopicDetailScreen.kt` | `Features/Discover/TopicDetailScreenSpecPolicy.swift` | 话题详情页（骨架/错误/空/列表四态判定、加载更多门控、头图 16:9 与底部安全区叠加、液态 dock 门控、双页签 ALL/HOT 与关注/发布按钮门控） |
| `search/TopicDetailViewModel.kt` | `Features/Discover/TopicDetailStatePolicy.swift` | 话题详情状态（详情/条目/偏移/是否更多/排序切换/发布中与错误；切换排序重置偏移重载） |
| `search/TopicDetailVisualPolicy.kt` | `Features/Discover/TopicDetailVisualPolicy.swift` | 话题详情参与按钮样式/尺寸、排序控件宽度与骨架显示条件 |
| `settings/AiAdvancedSettingsComponents.kt` | `Features/Settings/AiAdvancedSettingsComponentsPolicy.swift` | AI 高级参数（7 项覆盖计数与额外 JSON 对象校验） |
| `settings/AiChatSharedComponents.kt` | `Features/Settings/AiChatSharedComponentsPolicy.swift` | AI 聊天共用组件（token 用量 M/k 格式化、上下文窗口占比、输入框可发送门控） |
| `settings/AiImportExportDialogs.kt` | `Features/Settings/AiImportExportDialogsPolicy.swift` | AI 配置导入导出弹窗（通用导入可解析门控、批量导入确认与掩码 API Key） |
| `settings/AiModelConfigFormController.kt` | `Features/Settings/AiModelConfigFormControllerPolicy.swift` | AI 模型配置表单（18 字段、密钥默认隐藏清空、busy 合成与保存门控） |
| `settings/AiModelNativeSpecComponents.kt` | `Features/Settings/AiModelNativeSpecComponentsPolicy.swift` | AI 模型原生规格组件（量化/上下文窗口/能力标签、下载进度与端点能力缓存） |
| `settings/AiModelSettingsSubPages.kt` | `Features/Settings/AiModelSettingsSubPagesPolicy.swift` | AI 模型设置子页（共享键、三种子页往返与 page|fromPicker|sourceKey 序列化恢复） |
| `settings/AiProviderLogoBadge.kt` | `Features/Settings/AiProviderLogoBadgePolicy.swift` | AI 厂商官方 Logo 徽章规格（圆角 0.28*size、品牌底色、暗色描边透明度） |
| `settings/AiProviderSwitchboardComponents.kt` | `Features/Settings/AiProviderSwitchboardComponentsPolicy.swift` | AI 供应商切换面板（延迟四态排序键与设置助手/视频伴读/托管摘要短标签） |
| `settings/AiSkillSettingsComponents.kt` | `Features/Settings/AiSkillSettingsComponentsPolicy.swift` | AI 技能设置组件（技能列表、启停需已安装、安装卸载门控与错误刷新） |
| `settings/AnimationSettingsPolicy.kt` | `Features/Settings/AnimationSettingsPolicy.swift` | 液态玻璃通透/柔化/磨砂预览文案与百分比强度标签 |
| `settings/AppLanguage.kt` | `Features/Settings/AppLanguage.swift` | 应用语言枚举、locale 标签、重启提示与启动应用条件 |
| `settings/AppLanguageLocalePolicy.kt` | `Features/Settings/AppLanguageLocalePolicy.swift` | 应用语言 locale 标签应用与启动时应用已存储语言 |
| `settings/AppSegmentedControl.kt` | `Features/Settings/AppSegmentedControlPolicy.swift` | 设置分段控件（空选项不渲染；底栏液态玻璃规格；拖动选择默认关闭；选中索引解析） |
| `settings/AppThemeMode.kt` | `Features/Settings/AppThemeMode.swift` | 跟随系统/浅色/深色枚举、存储值互转与 fromValue |
| `settings/AppUpdateAutoCheckGate.kt` | `Features/Settings/AppUpdateAutoCheckGate.swift` | 同进程内自动更新检查单次门控；已提供 AppUpdateModel.autoCheckIfNeeded 接入 |
| `settings/AppearanceRecipeDialog.kt` | `Features/Settings/AppearanceRecipeDialogPolicy.swift` | 外观配方应用确认弹窗（配方预览主题、已应用禁用、内容滚动与对话框布局策略） |
| `settings/AppearanceRecipeStore.kt` | `Features/Settings/AppearanceRecipeUndoPolicy.swift` | 外观场景配方应用与撤销（仅恢复实际改变且当前值仍匹配的键） |
| `settings/AppearanceThemeSegmentPolicy.kt` | `Features/Settings/AppearanceThemeSegmentPolicy.swift` | 主题模式/种子色板样式选项与文案说明 |
| `settings/AppearanceUiPresetDescriptionPolicy.kt` | `Features/Settings/AppearanceUiPresetDescriptionPolicy.swift` | Material3/Miuix 界面风格标题与简介选择 |
| `settings/AppearanceUiPresetSegmentPolicy.kt` | `Features/Settings/AppearanceUiPresetSegmentPolicy.swift` | Material3/Miuix 界面风格分段选项 |
| `settings/AssistantDynamicDigest.kt` | `Features/Settings/AssistantDynamicDigestPolicy.swift` | 助手动态摘要（单账号单条缓存、过滤规则筛选、粒度与敏感密钥检查、空态文案） |
| `settings/AssistantIntelligentUi.kt` | `Features/Settings/AssistantIntelligentUiPolicy.swift` | 助手智能 UI 规范（<=6000 字符、8 项上限、7 动作类型、bvid 正则、色调同义词与 7 类默认标题） |
| `settings/AssistantMarkdownComponents.kt` | `Features/Settings/AssistantMarkdownComponentsPolicy.swift` | 助手 Markdown（表格分隔与对齐解析、ASCII 0.58 宽度估算、水平线与 3 种智能 UI 围栏） |
| `settings/AssistantPersonalContextComponents.kt` | `Features/Settings/AssistantPersonalContextComponentsPolicy.swift` | 个人上下文设置组件（四来源键与两套图标资源、选择全选与计数、确认可用与忙碌禁用、危险动作 tone、FlowRow 与 LiveRegion、卡片 16dp 与图标 24dp） |
| `settings/AssistantPersonalContextLoader.kt` | `Features/Settings/AssistantPersonalContextLoaderPolicy.swift` | 助手个人上下文加载（仅公开收藏夹、等待账号恢复校验稳定身份、历史点赞与取消透传） |
| `settings/AssistantPersonalContextPolicy.kt` | `Features/Settings/AssistantPersonalContextPolicy.swift` | 助手个人上下文（3600 字符/30 样本上限、5 来源、2 粒度、7/30 天窗口、隐私门控、端点提示与附件芯片） |
| `settings/AssistantPersonalOrganizationPolicy.kt` | `Features/Settings/AssistantPersonalOrganizationPolicy.swift` | AI 个人整理计划模型（收藏归类/关注分组）、参数解析、安全拒绝与结果判定 |
| `settings/AssistantSheetsComponents.kt` | `Features/Settings/AssistantSheetsComponentsPolicy.swift` | AI 助手面板（刚刚/N 分钟前/N 小时前/昨天/MM-dd HH:mm 时间文案、历史与重生成模型选择） |
| `settings/AssistantVideoResults.kt` | `Features/Settings/AssistantVideoResultsPolicy.swift` | 助手视频结果列表（标题/封面/时长/播放数、点击播放、折叠展开与空态） |
| `settings/AssistantVideoTools.kt` | `Features/Settings/AssistantVideoToolsPolicy.swift` | 助手视频工具（工具描述符、参数校验、敏感密钥拦截、时长排序筛选、账号缓存与结果脱敏） |
| `settings/BiliPaiIconLiveColorEditor.kt` | `Features/Settings/BiliPaiIconLiveColorEditorPolicy.swift` | B 站图标实时配色（432px 精确 ARGB 位图、bilipai_exact_fg_bg 快捷方式 id 与固定门控） |
| `settings/CacheClearUiPolicy.kt` | `Features/Settings/CacheClearUiPolicy.swift` | 缓存清理选项、预设目标集合、自动清理状态摘要、清理前后对比与确认文案 |
| `settings/CardMotionEditor.kt` | `Features/Settings/CardMotionEditorPolicy.swift` | 卡片动效编辑器（松手才入历史；撤销上限 12 步；选预设与保存配置独立） |
| `settings/CardTransitionMethodLabels.kt` | `Features/Settings/CardTransitionMethodLabels.swift` | 卡片转场方式枚举、设置 ID 与标签 |
| `settings/CardTransitionMotionDialog.kt` | `Features/Settings/CardTransitionMotionDialogPolicy.swift` | 卡片转场动效对话框（7 预设/6 曲线/4 模糊节奏键与 预设·时长·弹簧/曲线 摘要格式） |
| `settings/CommentBlockPreference.kt` | `Features/Settings/CommentBlockPreferencePolicy.swift` | 评论屏蔽偏好（等级 0/1..10 增减钳制、@ 提及模式、规则类型、保存确认与状态提示） |
| `settings/ContentDisplayPreferences.kt` | `Features/Settings/ContentDisplayPreferencesPolicy.swift` | 内容显示偏好（专注隐藏统计默认 false、四开关 id 与描述键、AI 白名单按行校验正数、引擎 HEURISTIC/展示 FOLD/下载源 OFFICIAL 默认值与锚点） |
| `settings/ContentDisplayPreferencesUi.kt` | `Features/Settings/ContentDisplayPreferencesUiPolicy.swift` | 内容显示偏好（13 个设置键、图片质量 0/40/70/90 档位、深色减亮与弹幕刷新率文案） |
| `settings/DarkThemeSchedule.kt` | `Features/Settings/DarkThemeSchedule.swift` | 深色主题定时区间判断、时间格式化与区间归一化 |
| `settings/DarkThemeStyle.kt` | `Features/Settings/DarkThemeStyle.swift` | 深色主题样式普通黑/AMOLED 纯黑枚举与 fromValue |
| `settings/DonateDialog.kt` | `Features/Settings/DonateDialogPolicy.swift` | 捐赠弹窗弹簧（刚度 500、无回弹阻尼比 1.0、可见阈值 0.001） |
| `settings/DonationDialogContainer.kt` | `Features/Settings/DonationDialogContainerPolicy.swift` | 赞赏弹窗容器（按锚点缩放平移、圆角裁切、弹出层表面类型与指针拦截） |
| `settings/DonationPreviewContainer.kt` | `Features/Settings/DonationPreviewContainerPolicy.swift` | 赞赏码预览展开动画（紧凑/预览锚点插值、低模糊预算降级、降低动效直切、空白收起） |
| `settings/DonationPreviewMotion.kt` | `Features/Settings/DonationPreviewMotion.swift` | 赞赏码预览容器尺寸按进度插值 |
| `settings/DonationQrResource.kt` | `Features/Settings/DonationQrResource.swift` | 赞赏码渠道枚举与资源名映射 |
| `settings/DonationQrSaver.kt` | `Features/Settings/DonationQrSaverPolicy.swift` | 赞赏码以原始 JPEG 字节写入相册 Pictures/BiliPai，失败清理、取消透传 |
| `settings/EffectPreviewActions.kt` | `Features/Settings/EffectPreviewActionsPolicy.swift` | 玻璃/渐进模糊效果预览选择、对话框宽度与最大高度比例 |
| `settings/ExpandableThemeHomePreview.kt` | `Features/Settings/ExpandableThemeHomePreviewPolicy.swift` | 可展开主题首页预览（折叠/展开、点击或拖拽收起、返回拦截、内容裁切与高度约束） |
| `settings/FeedSourcePreference.kt` | `Features/Settings/FeedSourcePreferencePolicy.swift` | 首页来源偏好（来源列表、启用集合、至少保留一个来源、展开收起与重置） |
| `settings/FullscreenActionCountPreference.kt` | `Features/Settings/FullscreenActionCountPreferencePolicy.swift` | 全屏互动计数显示开关摘要（全部关闭/顿号拼接）与默认副标题 |
| `settings/HapticScenePreference.kt` | `Features/Settings/HapticScenePreferencePolicy.swift` | 触感场景偏好（逐场景开关、全局联动、标签描述映射与有效场景解析） |
| `settings/HomeCardSettingsPreview.kt` | `Features/Settings/HomeCardSettingsPreviewPolicy.swift` | 首页卡片设置预览（时长样式、列数、标题行数、预览尺寸与无素材回退） |
| `settings/HomeDarkWallpaperRow.kt` | `Features/Settings/HomeDarkWallpaperRowPolicy.swift` | 首页深色壁纸设置行（当前壁纸预览、变换方式归一、选择图片与恢复默认） |
| `settings/HomeFeedSettingsSection.kt` | `Features/Settings/HomeFeedSettingsSectionPolicy.swift` | 首页与动态设置（搜索历史条数 0=不限制、去重次数 0..999=关闭、冷却天数与 10 个设置键） |
| `settings/HomeLayoutPreviewPolicy.kt` | `Features/Settings/HomeLayoutPreviewPolicy.swift` | 首页布局预览窗口（当前/紧凑 390x844/竖屏 900x1200/横屏 1280x800 与列数作用域匹配） |
| `settings/HomePreviewVisuals.kt` | `Features/Settings/HomePreviewVisualsPolicy.swift` | 首页预览视觉（壁纸模糊/压暗、省流降配、卡片圆角与预览宽度） |
| `settings/LineIconColorPreference.kt` | `Features/Settings/LineIconColorPreferencePolicy.swift` | 线性图标颜色偏好（跟随主题或自定义颜色、十六进制显示、预览色块、恢复默认与 IME 适配） |
| `settings/LiquidGlassLivePreview.kt` | `Features/Settings/LiquidGlassLivePreviewPolicy.swift` | 液态玻璃预览（三锚点 0/0.5/1 与 0.001 吸附、6 参数插值与 CUSTOM 两段投影距离） |
| `settings/LiquidGlassSavedPresets.kt` | `Features/Settings/LiquidGlassSavedPresetsPolicy.swift` | 液态玻璃预设管理（命名校验与长度上限、保存/重命名/删除/应用/导出与重复名拦截） |
| `settings/LiquidGlassScenePreference.kt` | `Features/Settings/LiquidGlassScenePreferencePolicy.swift` | 液态玻璃场景偏好（逐场景开关、全局开关联动、有效状态与切换映射） |
| `settings/LoginActivityViewModel.kt` | `Features/Settings/LoginActivityViewModelPolicy.swift` | 登录活动（通用分栏、设备/记录两栏门控、成功替换与「加载登录设备失败」/「加载登录记录失败」回退） |
| `settings/PlaybackCdnPreferenceMenu.kt` | `Features/Settings/PlaybackCdnPreferenceMenuPolicy.swift` | CDN 测速弹窗（0..1000 九档刻度等角插值与 %.1f Mbps 文案） |
| `settings/PlaybackConsolidatedPolicy.kt` | `Features/Settings/PlaybackConsolidatedPolicy.swift` | 离开播放行为、双指调速、视频笔记显示、显示缩放与底栏滚动模式合并语义与解析 |
| `settings/PlaybackSettingDirectory.kt` | `Features/Settings/PlaybackSettingDirectoryPolicy.swift` | 设置目录（3 个固定设置键、标题查找回退与 10 常用键中文标题映射） |
| `settings/PlaybackSettingsSelectionPolicy.kt` | `Features/Settings/PlaybackSettingsSelectionPolicy.swift` | 分段选中索引/标签、省流画质上限、滑动切换阈值、默认画质/音质选项与副标题文案 |
| `settings/PlaybackSpeedOptionsMenuPreference.kt` | `Features/Settings/PlaybackSpeedOptionsMenuPolicy.swift` | 倍速选项菜单紧凑入口、编辑器最大高度 75% 与选项摘要 |
| `settings/PluginCapabilityUiPolicy.kt` | `Features/Settings/PluginCapabilityUiPolicy.swift` | 插件能力 UI 模型（能力标签与显式授权要求、皮肤包预览字段与已安装皮肤可删条件） |
| `settings/ProgressiveBlurComparisonPreview.kt` | `Features/Settings/ProgressiveBlurComparisonPreviewPolicy.swift` | 渐进模糊对比预览（采样进度滑杆、左右对比布局、SDK 31 门槛与遮罩降级提示） |
| `settings/SettingsAdditionalDirectory.kt` | `Features/Settings/SettingsAdditionalDirectoryPolicy.swift` | 设置附加目录（9 个附加 setting id、卡片移除/背景模式标签、官方振动轨标题与条目别名检索） |
| `settings/SettingsAppNavigationPolicy.kt` | `Features/Settings/SettingsAppNavigationPolicy.swift` | 设置子树/搜索路由判定与平板双栏分类解析、详情面板显示门控 |
| `settings/SettingsAssistantActionPolicy.kt` | `Features/Settings/SettingsAssistantActionPolicy.swift` | 设置助手动作（规范化设置键、开关标题与启停后果文案、插件权限校验与串行写入） |
| `settings/SettingsAssistantCatalogPolicy.kt` | `Features/Settings/SettingsAssistantCatalogPolicy.swift` | 设置助手分类总览、目录分组与按分类/关键词过滤 |
| `settings/SettingsAssistantHistoryStore.kt` | `Features/Settings/SettingsAssistantHistoryStorePolicy.swift` | 助手历史持久化（会话上限 30、每会话 24 轮、答案/推理字符截断、敏感密钥检查与串行写入） |
| `settings/SettingsAssistantMotionControls.kt` | `Features/Settings/SettingsAssistantMotionControlsPolicy.swift` | 动效与玻璃控件（21 个键常量与卡片转场 14 项/液态玻璃 12 项展开分组） |
| `settings/SettingsAssistantPlugin.kt` | `Features/Settings/SettingsAssistantPluginPolicy.swift` | 设置助手插件入口（启用查询与 11 助手错误/5 配置错误的消息键映射） |
| `settings/SettingsAssistantProtocol.kt` | `Features/Settings/SettingsAssistantProtocolPolicy.swift` | 设置助手协议（4 态回复、错误分类映射、10 轮保留 4 条裁剪与 12000 字符预算） |
| `settings/SettingsAssistantRegistry.kt` | `Features/Settings/SettingsAssistantRegistryPolicy.swift` | 设置助手原生设置注册表（5 值类型、浮点/贝塞尔规范化、单位剥离、6 档速度归一与 21 敏感关键词拦截） |
| `settings/SettingsAssistantScreen.kt` | `Features/Settings/SettingsAssistantScreenPolicy.swift` | 设置助手页（入口显隐含插件启用与容器判定、最小按钮 48dp、隐私锁同步与挂起入口消费、新会话确认门控、代数/配置/启用重置条件、配置目标 BuiltinPluginSettings、预览图索引与重生成轮次边界） |
| `settings/SettingsAssistantStore.kt` | `Features/Settings/SettingsAssistantStorePolicy.swift` | 设置助手工具预算（5 轮/24 步上限与达限收尾提示文案） |
| `settings/SettingsAssistantToolPolicy.kt` | `Features/Settings/SettingsAssistantToolPolicy.swift` | 设置助手原生工具（12 个内部 id/adapter 名映射、4 提案计划与 16 变更上限与结果结构） |
| `settings/SettingsAssistantViewModel.kt` | `Features/Settings/SettingsAssistantViewModelPolicy.swift` | 设置助手 ViewModel（计划反馈默认值、变更/整理挂起对话框含 turnId+confirmationId、发送预览、UiState 全字段、generating 判定、置顶技能启用过滤、插件禁用与代数变化重置、撤销门控、隐私锁定） |
| `settings/SettingsCardMotionPreview.kt` | `Features/Settings/SettingsCardMotionPreviewPolicy.swift` | 卡片动效预览（本地示意场景展示开关作用，不启动播放器、不改真实页面转场状态） |
| `settings/SettingsConfiguration.kt` | `Features/Settings/SettingsConfigurationPolicy.swift` | 设置配置常量与图标字形选项（Phosphor/Phosphor Global/Original 的标题与描述映射） |
| `settings/SettingsDescriptionIndex.kt` | `Features/Settings/SettingsDescriptionIndexPolicy.swift` | 设置静态描述索引（settingId 查找与缺失回退、覆盖率统计） |
| `settings/SettingsDestinationCopy.kt` | `Features/Settings/SettingsDestinationCopyPolicy.swift` | 设置目的地文案单一来源（分类入口、分组行与搜索索引共用标题与摘要） |
| `settings/SettingsDetailNavigation.kt` | `Features/Settings/SettingsDetailNavigationPolicy.swift` | 设置详情导航条目（配色/字体/播放/网络/隐私的标题、图标角色与设置键归属；分节下推） |
| `settings/SettingsDiscoveryPolicy.kt` | `Features/Settings/SettingsDiscoveryPolicy.swift` | 外观/播放场景配方定义、隐藏亮点配置与发现入口 |
| `settings/SettingsDynamicDescriptionIndex.kt` | `Features/Settings/SettingsDynamicDescriptionIndexPolicy.swift` | 设置动态描述索引（按 settingId 返回状态相关描述，搜索不依赖开关状态，含列表型说明） |
| `settings/SettingsEditState.kt` | `Features/Settings/SettingsEditState.swift` | 未编辑时跟随存储、首次编辑后由本地草稿持有的通用编辑状态 |
| `settings/SettingsEntranceMotionPolicy.kt` | `Features/Settings/SettingsEntranceMotionPolicy.swift` | 设置卡片动效等级与入口启动条件 |
| `settings/SettingsEntryVisualPolicy.kt` | `Features/Settings/SettingsEntryVisualPolicy.swift` | 设置入口图标语义样式与配色（Miuix 七彩 / Material 3 中性） |
| `settings/SettingsFeaturePreview.kt` | `Features/Settings/SettingsFeaturePreviewPolicy.swift` | 设置功能预览动画（时长、低模糊预算 0dp、降动效静态帧、循环与滚动偏移） |
| `settings/SettingsFunctionIcon.kt` | `Features/Settings/SettingsFunctionIconPolicy.swift` | 设置分类图标配色索引（按根分类映射共享偏好图标调色板） |
| `settings/SettingsItemAnchor.kt` | `Features/Settings/SettingsItemAnchorPolicy.swift` | 设置项搜索定位高亮（命中搜索词滚动到该项并闪烁边框，固定时长，离屏不触发） |
| `settings/SettingsItemPath.kt` | `Features/Settings/SettingsItemPathPolicy.swift` | 设置项搜索路径（设置 / 根分类 / 页面 / 分组）用于搜索与深链定位 |
| `settings/SettingsLegacyCurrentValuePolicy.kt` | `Features/Settings/SettingsLegacyCurrentValuePolicy.swift` | 历史设置搜索条目当前值推导 |
| `settings/SettingsLocalBackHandler.kt` | `Features/Settings/SettingsLocalBackHandlerPolicy.swift` | 设置内局部返回受全局预测性返回开关控制，关闭后仍可边缘返回并直接完成 |
| `settings/SettingsNavDestination.kt` | `Features/Settings/SettingsNavDestination.swift` | 设置导航首页/搜索/分类目的地与标题解析 |
| `settings/SettingsNavHierarchyPolicy.kt` | `Features/Settings/SettingsNavHierarchyPolicy.swift` | 设置路由子树/层级深度/父路由/分类归属与 iOS push-pop 过渡判定 |
| `settings/SettingsNavigationContainerOrigin.kt` | `Features/Settings/SettingsNavigationContainerOriginPolicy.swift` | 设置导航容器形变源（点击时捕获源坐标与圆角、返回落地样式、壁纸背板可见透明表面） |
| `settings/SettingsOptionPreviewThumb.kt` | `Features/Settings/SettingsOptionPreviewThumbPolicy.swift` | 设置选项 44x30 装饰小样（信息流列数 1..6、标签/顶栏参数、列表项 0..2 与图标 0..4 档） |
| `settings/SettingsRootCategoryCopy.kt` | `Features/Settings/SettingsRootCategoryCopy.swift` | 设置根分类枚举及标题/副标题文案 |
| `settings/SettingsRootCategoryPolicy.kt` | `Features/Settings/SettingsRootCategoryPolicy.swift` | 设置根分类规范化、导航/搜索目标映射与根分类属性 |
| `settings/SettingsSceneRecipesSection.kt` | `Features/Settings/SettingsSceneRecipesSectionPolicy.swift` | 场景配方栏（外观 4 配方/播放 3 配方、图标语义与撤销/聚焦卡片状态） |
| `settings/SettingsScreenPolicy.kt` | `Features/Settings/SettingsScreenPolicy.swift` | 设置页底栏滚动显隐、返回目标优先级与底栏预留高度 |
| `settings/SettingsSearchFocusPolicy.kt` | `Features/Settings/SettingsSearchFocusPolicy.swift` | 设置搜索焦点 ID 常量、滚动定位键与场景详情焦点解析 |
| `settings/SettingsSearchLocalization.kt` | `Features/Settings/SettingsSearchLocalizationPolicy.swift` | 设置搜索项标题本地化映射（settingId → 标题键；未知返回 nil；覆盖导航/助手/动画等条目） |
| `settings/SettingsSearchNavigationPolicy.kt` | `Features/Settings/SettingsSearchNavigationPolicy.swift` | 设置搜索结果→导航目标解析（特殊入口、场景条目与根分类回退） |
| `settings/SettingsSearchPolicy.kt` | `Features/Settings/SettingsSearchSpecPolicy.swift` | 设置搜索策略（41 项 SearchTarget、结果与条目结构、settingId 小写与 path 回退、查询归一与匹配/排序分档、主题别名 40+ 关键词、settingId legacy.001 与最大 50 条） |
| `settings/SettingsSectionFocus.kt` | `Features/Settings/SettingsSectionFocusPolicy.swift` | 设置分组焦点定位与来源/目标页并存时的清除门控 |
| `settings/SettingsSelectionComponents.kt` | `Features/Settings/SettingsSelectionComponentsPolicy.swift` | 设置单选偏好项标题截断全角冒号前部分、选项映射与共享前导内容槽 |
| `settings/SettingsSemanticIconPolicy.kt` | `Features/Settings/SettingsSemanticIconRolesPolicy.swift` | 设置语义图标角色（11 触感场景与 41 搜索目标映射、Telegram/Twitter 复用 OPEN_LINKS 与字形二选一） |
| `settings/SettingsSharedContainerSource.kt` | `Features/Settings/SettingsSharedContainerSourcePolicy.swift` | 设置共享容器源（根坐标边界捕获、返回落地样式、同边界判定与会话键） |
| `settings/SettingsSiblingIconPalettePolicy.kt` | `Features/Settings/SettingsSiblingIconPalettePolicy.swift` | 设置页同级条目七彩入口色板、floorMod 取色与中性色回退 |
| `settings/SettingsTextCopyPreference.kt` | `Features/Settings/SettingsTextCopyPreferencePolicy.swift` | 全局文字点击复制偏好项锚点、默认值与摘要 |
| `settings/SettingsViewModel.kt` | `Features/Settings/SettingsViewModelPolicy.swift` | 设置 ViewModel（诊断三态与启动条件、默认 MATERIAL3 与硬解 true、液态玻璃模式/强度/可读性、图标键别名与 12 个预设、缓存目标与错误回退、锁串行写） |
| `settings/SettingsVisualSpec.kt` | `Features/Settings/SettingsVisualSpec.swift` | 设置页视觉尺寸规范（水平边距/分组间距/圆角/图标气泡等）与滚动宿主枚举 |
| `settings/SkinDetailPreviewOverlay.kt` | `Features/Settings/SkinDetailPreviewOverlayPolicy.swift` | 皮肤详情预览设备规格（0.43..0.68 比例、1.55 开孔判定、圆角/开孔/状态栏分数钳制与最多 5 底栏项） |
| `settings/SpacePrivacyPolicy.kt` | `Features/Settings/SpacePrivacyPolicy.swift` | 空间隐私分组/选项字段与反转语义、仅提交实际修改的已知开关 |
| `settings/SpacePrivacyViewModel.kt` | `Features/Settings/SpacePrivacyViewModelPolicy.swift` | 空间隐私（差异 changes、加载三门控与未登录提示、修改/保存门控、保存成功/失败保留草稿文案） |
| `settings/SplashRandomPoolPreviewPolicy.kt` | `Features/Settings/SplashRandomPoolPreviewPolicy.swift` | 开屏随机池预览去重/截取前 3 个 |
| `settings/SystemBrightnessPermissionPolicy.kt` | `Features/Settings/SystemBrightnessPermissionPolicy.swift` | 系统亮度开关启用/禁用/请求权限动作与归一化 |
| `settings/TelemetryDisclosurePolicy.kt` | `Features/Settings/TelemetryDisclosurePolicy.swift` | 遥测总开关/副标题与四段披露文案 |
| `settings/ThemeCustomColorPickerDialog.kt` | `Features/Settings/ThemeCustomColorPickerDialogPolicy.swift` | 主题取色（HSV 钳制、6 位 HEX 校验与百分比/角度取整） |
| `settings/ThemeHomePreview.kt` | `Features/Settings/ThemeHomePreviewPolicy.swift` | 主题首页预览小卡（选中态、主题色采样、16:9 比例、圆角与无障碍描述） |
| `settings/ThemeOptionPreviewThumb.kt` | `Features/Settings/ThemeOptionPreviewThumbPolicy.swift` | 外观单选示意图（浅色/深色/纯黑类型、固定尺寸圆角缩略图与调色板参数） |
| `settings/ThemePreferencePolicy.kt` | `Features/Settings/ThemePreferencePolicy.swift` | 主题模式/AMOLED 旧值兼容、MD3 取色来源与自定义十六进制色值归一化/校验 |
| `settings/ThemePresentationQuickBar.kt` | `Features/Settings/ThemePresentationQuickBarPolicy.swift` | 界面风格（Material 3 / Miuix）选项、当前激活映射与切换目标 |
| `settings/ThemePreviewCoverArt.kt` | `Features/Settings/ThemePreviewCoverArtPolicy.swift` | 主题配色预览封面插画参数（城市/声波变体、渐变色与柱高序列） |
| `settings/ThemeStylePalettePreview.kt` | `Features/Settings/ThemeStylePalettePreviewPolicy.swift` | 色彩风格三色小样版式（22dp 圆形、主色/第三色/主色容器三区与描边） |
| `settings/UiSkinCompositionPreview.kt` | `Features/Settings/UiSkinCompositionPreviewPolicy.swift` | 皮肤合成预览（首页/个人页 Tab、9 图层路径解析、颜色回退与深浅前景 0x1F2329/白） |
| `settings/WallpaperCompatibilitySettings.kt` | `Features/Settings/WallpaperCompatibilitySettingsPolicy.swift` | 壁纸取色兼容性设置（壁纸生成调色板、手动色种、系统壁纸选择、软件解码与取消透传） |
| `settings/WallpaperEffectSliderControls.kt` | `Features/Settings/WallpaperEffectSliderControlsPolicy.swift` | 壁纸模糊度与压暗滑杆（拖动只更新预览草稿、松手保存、范围钳制与恢复默认） |
| `settings/WallpaperPaletteEditor.kt` | `Features/Settings/WallpaperPaletteEditorPolicy.swift` | 壁纸取色调色板编辑（按色彩角色覆盖、十六进制文本、亮度前景判定、恢复默认） |
| `settings/backup/AppBackupArchiveEngine.kt` | `Features/Settings/AppBackupArchiveEnginePolicy.swift` | 应用备份归档（schema 2、manifest.json、16MiB 上限、三域分类与 js 插件包路径校验） |
| `settings/diagnostics/PerformanceCaptureConsentContent.kt` | `Features/Settings/PerformanceCaptureConsentPolicy.swift` | 性能采集知情说明（采集时长/标记锁定/记录范围/隐私边界与排版规格） |
| `settings/diagnostics/PerformanceCaptureSection.kt` | `Features/Settings/PerformanceCaptureSectionPolicy.swift` | 性能采集设置区（采集/历史/预览设置键、历史上限 20、采集中状态与清空确认） |
| `settings/diagnostics/PerformanceHistoryChart.kt` | `Features/Settings/PerformanceHistoryChartPolicy.swift` | 性能历史折线图（采样点、悬停/键盘选择、无障碍描述与明暗主题对比度阈值） |
| `settings/diagnostics/PerformanceHistoryScreen.kt` | `Features/Settings/PerformanceHistoryScreenPolicy.swift` | 性能历史对比（同条件/已完成/含 scope 的基线选择、video/home 优先 scope 与条件文案） |
| `settings/diagnostics/PerformanceReportPreviewDialog.kt` | `Features/Settings/PerformanceReportPreviewDialogPolicy.swift` | 性能报告预览弹窗（内容区滚动、标题与操作区由共用弹窗保留、复制/分享入口） |
| `settings/diagnostics/ProcessMemoryScreen.kt` | `Features/Settings/ProcessMemoryScreenPolicy.swift` | 实时内存占用页（diagnostics.process_memory、250dp 图例宽、7 色深浅色板与占比计算） |
| `settings/diagnostics/StartupRecoveryActivity.kt` | `Features/Settings/StartupRecoveryActivityPolicy.swift` | 启动诊断应急界面（仅平台控件不加载主题/播放器；夜间主题；不转发外部 extra） |
| `settings/highlights/UpdateHighlightPolicy.kt` | `Features/Settings/UpdateHighlightCatalogPolicy.swift` | 更新亮点（9 条上限、18 动作/27 图标、水位与首装基线、自动弹出/保持/首页路由门控与纪念版标签） |
| `settings/highlights/UpdateHighlightsHost.kt` | `Features/Settings/UpdateHighlightsHostPolicy.swift` | 更新亮点图标映射（26 图标与 15 动作回退到图标名、默认 AutoAwesome 与 0.22/1/0.36/1 缓动） |
| `settings/policy/AppearanceSettingsLayoutPolicy.kt` | `Features/Settings/AppearanceSettingsLayoutPolicy.swift` | 外观设置页可展开/紧凑模式底部留白计算 |
| `settings/policy/ReleaseChannelDisclaimer.kt` | `Features/Settings/ReleaseChannelDisclaimer.swift` | 官方 GitHub/Telegram 频道与交流群 URL 常量 |
| `settings/policy/SettingsTabletLayoutPolicy.kt` | `Features/Settings/SettingsTabletLayoutPolicy.swift` | 设置页分栏阈值 840/折叠铰链 600、单栏内容条件与三档分栏比例/内边距/最大宽度 |
| `settings/policy/VisualEffectTogglePolicy.kt` | `Features/Settings/VisualEffectTogglePolicy.swift` | 顶栏模糊/渐进模糊与底栏模糊/液态玻璃开启时互斥、关闭保留对方状态 |
| `settings/screen/AnimationSettingsScreen.kt` | `Features/Settings/AnimationSettingsScreenPolicy.swift` | 动画设置页（21 项设置 id 到本地化标题键映射、高级模式标题、Foldable/Glass/Touch 链接过滤、固定 Glass 链接、顶栏模糊受减动效约束） |
| `settings/screen/AppearanceSettingsScreen.kt` | `Features/Settings/AppearanceSettingsScreenPolicy.swift` | 外观设置页（APPEARANCE/HOME 两模式与标题键、液态玻璃需 SDK31、语言重启三文案、MD3 滑条布局与 72ms 触感节流、DPI 默认 100% 与百分比/副标题、六分段选项、底部内边距） |
| `settings/screen/BlockedListFileService.kt` | `Features/Settings/BlockedListFileService.swift` | 黑名单 JSON 文件导出/导入与 bilipai-blocked-ups-<epochMs>.json 文件名 |
| `settings/screen/BlockedListScreen.kt` | `Features/Settings/BlockedListScreenPolicy.swift` | 黑名单页（本地/B 站双 Tab 与 UID/等级/注销/会员/粉丝/投稿元信息行拼接） |
| `settings/screen/BottomBarSettingsScreen.kt` | `Features/Settings/BottomBarSettingsScreenPolicy.swift` | 导航设置（13 个底栏项默认可删标记、10 个顶栏项与默认 5 项） |
| `settings/screen/CommentArchivePolicy.kt` | `Features/Settings/CommentArchivePolicy.swift` | 由评论 oid/type 生成视频/专栏/动态原内容地址 |
| `settings/screen/CommentFraudHistoryScreen.kt` | `Features/Settings/CommentFraudHistoryScreenPolicy.swift` | 评论查重历史（7 状态标签与 bilibili:// 评论跳转 scheme 的 4 种参数拼接） |
| `settings/screen/ContentFilterHistoryScreen.kt` | `Features/Settings/ContentFilterHistoryScreenPolicy.swift` | 内容过滤历史页（命中记录列表、撤销/清空确认、分组标签、空态与导航栏内边距） |
| `settings/screen/CustomPushQrSheets.kt` | `Features/Settings/CustomPushQrSheetsPolicy.swift` | 自定义推送二维码面板（二维码位图、复制、关闭、导航栏内边距与过期提示） |
| `settings/screen/CustomPushSettingsScreen.kt` | `Features/Settings/CustomPushSettingsPolicy.swift` | 自定义推送设置（令牌长度 <=16 原样、否则前 8+…+后 6 脱敏与 https 端点校验） |
| `settings/screen/DarkThemeSchedulePreference.kt` | `Features/Settings/DarkThemeSchedulePreferencePolicy.swift` | 深色模式定时开关（起止时间、跨午夜区间判定、时间选择弹窗确认与 HH:mm 格式化） |
| `settings/screen/FoldableUnfoldDiagnosticsSheet.kt` | `Features/Settings/FoldableUnfoldDiagnosticsSheetPolicy.swift` | 折叠屏诊断（cont/onChange/oneShot/special 模式、传感器摘要格式与探针结论判定） |
| `settings/screen/FoldableUnfoldLivePreviewCard.kt` | `Features/Settings/FoldableUnfoldLivePreviewCardPolicy.swift` | 折叠屏铰链预览卡（初始 98°、Flat 判定、Flip 悬停区与手动形态优先） |
| `settings/screen/GamepadControlSettingsScreen.kt` | `Features/Settings/GamepadControlSettingsScreenPolicy.swift` | 手柄控制设置页（三模式与光标预览 64dp、冲突槽取首个与确认、自定义清除与全部重置、按键显示优先级与触发器组合、5s 捕获超时、四品牌配置档与作用域键） |
| `settings/screen/IconSettingsScreen.kt` | `Features/Settings/IconSettingsScreenPolicy.swift` | 应用图标设置（9 图标键、容器色 30% 混色、主题图标与明暗 3D/雪未来变体资源） |
| `settings/screen/JsonPluginEditorScreen.kt` | `Features/Settings/JsonPluginEditorScreenPolicy.swift` | JSON 规则插件编辑页（规则列表、启停开关、删除确认、校验失败提示与导入导出） |
| `settings/screen/JsonRuleSourceEditorScreen.kt` | `Features/Settings/JsonRuleSourceEditorScreenPolicy.swift` | JSON 规则源码编辑页（源码校验、错误信息、脏状态、保存禁用与返回确认） |
| `settings/screen/JsonSourceCodeField.kt` | `Features/Settings/JsonSourceCodeFieldPolicy.swift` | JSON 源码输入框（语法高亮区间、括号匹配、错误语义、行列统计、禁自动大写与水平滚动） |
| `settings/screen/KeyboardShortcutsSettingsScreen.kt` | `Features/Settings/KeyboardShortcutsSettingsScreenPolicy.swift` | 键盘快捷键设置（15 槽位标题、键位标签行与自定义标记） |
| `settings/screen/LoginActivitySettingsScreen.kt` | `Features/Settings/LoginActivitySettingsScreenPolicy.swift` | 登录活动设置页（按账号身份加载、空态、当前设备标记、底部导航栏内边距与身份切换刷新） |
| `settings/screen/MessageNotificationSettingsScreen.kt` | `Features/Settings/MessageNotificationSettingsScreenPolicy.swift` | 消息通知设置页（权限请求两种来源、四条状态流与默认值、回前台重查权限、API33+ POST_NOTIFICATIONS、渠道模式与通知模式键、预览运行标志与保存失败提示） |
| `settings/screen/OpenSourceLicensesScreen.kt` | `Features/Settings/OpenSourceLicensesScreenPolicy.swift` | 开源许可证页（14 项核心库清单与许可证/URL/16b 描述键、GPL/BSD/MIT/Apache 分类、按名查询与计数、点击外部打开） |
| `settings/screen/PermissionSettingsScreen.kt` | `Features/Settings/PermissionSettingsScreenPolicy.swift` | 权限管理页（必要/自动授予分组、API37 本地网络文案与自定义检查、存储 scoped_storage 恒授予、授权状态计算式、三类设置跳转与状态文案键） |
| `settings/screen/PlaybackNetworkSettingsScreen.kt` | `Features/Settings/PlaybackNetworkSettingsScreenPolicy.swift` | 播放网络设置页（CDN 偏好默认与反解、弹性缓冲同步初值、弱网提示默认 true、DoH 端点校验、三并发预设与三代理模式键、高级区折叠与底部导航栏内边距） |
| `settings/screen/PlaybackSettingsScreen.kt` | `Features/Settings/PlaybackSettingsScreenPolicy.swift` | 播放设置页（五分页与文案键、Network 子页提前返回、导航标题回退、外部滚动宿主与顶栏模糊、小窗五组与全屏十组枚举、itemKey/回退及全屏 forSetting 61 项映射、小窗四模式标签与说明、蓝牙媒体键三行为、九种音乐主题色、弧形歌词倾斜与方向、省流三模式、画质 126 杜比视界映射、系统设置写权限判定） |
| `settings/screen/PluginCenterBottomDock.kt` | `Features/Settings/PluginCenterBottomDockPolicy.swift` | 插件中心底部悬浮坞（两 Tab、12+28dp 余量、236 宽×字号钳制与玻璃/模糊/无三态） |
| `settings/screen/PluginsScreen.kt` | `Features/Settings/PluginsScreenPolicy.swift` | 插件中心（皮肤导入错误归一、33554432 上限、HTTP 码解析、8KiB 块与常用入口顺序） |
| `settings/screen/SettingsCategoryBreadcrumb.kt` | `Features/Settings/SettingsCategoryBreadcrumbPolicy.swift` | Miuix 设置分类面包屑（设置 / 分类标题），仅 Miuix 风格显示 |
| `settings/screen/SettingsCategoryScreen.kt` | `Features/Settings/SettingsCategoryScreenPolicy.swift` | 设置分类屏参数（根分类、返回、强制单栏内容、各分类入口回调路由） |
| `settings/screen/SettingsNavigationIconPreviewPolicy.kt` | `Features/Settings/SettingsNavigationIconPreviewPolicy.swift` | 底部/顶部分区导航图标角色与 Material/Phosphor/Miuix 资源名映射 |
| `settings/screen/SettingsScreen.kt` | `Features/Settings/SettingsScreenSpecPolicy.swift` | 设置主页（入场/退场转场与 ready 门控、分析与崩溃默认 true、动态页签可见性切换、三类权限跳转映射、缓存清理四目标分块、分节顺序与搜索入口） |
| `settings/screen/SettingsSearchHistorySection.kt` | `Features/Settings/SettingsSearchHistorySectionPolicy.swift` | 设置搜索历史区（12 个快捷主题、历史去重上限、单条移除与清空、点击回填查询） |
| `settings/screen/SettingsSearchScreen.kt` | `Features/Settings/SettingsSearchScreenPolicy.swift` | 设置搜索页（查询状态、结果/历史/快捷主题分支、清空按钮、导航栏内边距与结果点击） |
| `settings/screen/SettingsSearchUi.kt` | `Features/Settings/SettingsSearchUiPolicy.swift` | 设置搜索行布局（值超过 10 字或含顿号移到摘要行、短状态值留右侧、空态条件） |
| `settings/screen/SettingsTabletRouteShell.kt` | `Features/Settings/SettingsTabletRouteShellPolicy.swift` | 设置平板双栏壳（宽度 840dp/折叠姿态分栏、分类同层替换、搜索/子树路由键判定） |
| `settings/screen/SettingsTabletShell.kt` | `Features/Settings/SettingsTabletShellPolicy.swift` | 平板设置双栏外壳（详情显示门控、搜索激活隐藏空详情与分类数量） |
| `settings/screen/SkinCatalogScreen.kt` | `Features/Settings/SkinCatalogScreenPolicy.swift` | 皮肤目录（5 筛选、动效 5 能力判定、名称/id 搜索与回退元数据 5 字段） |
| `settings/screen/SpacePrivacySettingsScreen.kt` | `Features/Settings/SpacePrivacySettingsScreenPolicy.swift` | 空间隐私设置页（身份不匹配回退 loading、保存中忽略返回、有改动确认放弃与返回处理启用条件） |
| `settings/screen/ThemeSkinScreen.kt` | `Features/Settings/ThemeSkinScreenPolicy.swift` | 主题皮肤管理页（FULL_SKIN 导入默认、导入预览/错误与删除/管理弹窗状态） |
| `settings/screen/ThemeTimeWheelPicker.kt` | `Features/Settings/ThemeTimeWheelPickerPolicy.swift` | 主题定时时间滚轮（小时 0..23、分钟 5 分钟步进取整、选中吸附与分钟回算） |
| `settings/screen/TipsSettingsScreen.kt` | `Features/Settings/TipsSettingsScreenPolicy.swift` | 使用小贴士页（基础 4/隐藏 6/进阶 4 条目与动作资源键、动作搜索焦点与目标映射表、底部安全区 +32dp、配方引导默认开启） |
| `settings/share/MaterialSettingsTransferActions.kt` | `Features/Settings/MaterialSettingsTransferActionsPolicy.swift` | 设置迁移四操作（导出/分享/导入/保存）共享忙碌状态与 8dp 间距 |
| `settings/share/SettingsShareModels.kt` | `Features/Settings/SettingsShareModels.swift` | 设置分享/导入导出配置模型与预览/结果/会话结构 |
| `settings/share/SettingsSharePolicy.kt` | `Features/Settings/SettingsSharePolicySpec.swift` | 设置分享（主题新旧键导入归一与调试主题回退、5 分区扁平化/过滤/导入预览、预设值名映射与文件名前缀） |
| `settings/share/SettingsShareScreen.kt` | `Features/Settings/SettingsShareScreenPolicy.swift` | 设置分享页（导出 CreateDocument JSON 与导入 OpenDocument 触发、备份动作标记、标题/导入确认/跳过查看/失败文案键、进入加载已保存配置） |
| `settings/share/SettingsShareService.kt` | `Features/Settings/SettingsShareServicePolicy.swift` | 设置分享服务（默认与液态玻璃配置名、内置资产与 bundled_default_applied_v1 标记、私有键 home_wallpaper_uri、JSON 三选项、配置目录 settings-profiles、三不可用错误文案） |
| `settings/share/SettingsShareViewModel.kt` | `Features/Settings/SettingsShareViewModelPolicy.swift` | 设置分享 ViewModel（忙碌门控与 runAction 异常语义、14 组动作文案键、配置保存覆盖删除恢复、导出/分享/导入会话与状态文案） |
| `settings/ui/AboutBackgroundEditor.kt` | `Features/Settings/AboutBackgroundEditorPolicy.swift` | 关于页背景编辑器（纯色/渐变/图片类型、模糊与压暗范围、实时预览、恢复默认） |
| `settings/ui/AboutCardShapeEditor.kt` | `Features/Settings/AboutCardShapeEditorPolicy.swift` | 关于卡片形状编辑（圆角与内边距范围钳制、重置条件、保存与 IME 适配） |
| `settings/ui/AboutDevelopersHoneycomb.kt` | `Features/Settings/AboutDevelopersHoneycombPolicy.swift` | 开发者蜂巢网格（卡片/全屏缩放边界、√3/2 行高、6 方向轴向环与中心/边缘/拉入参数） |
| `settings/ui/CacheClearAnimation.kt` | `Features/Settings/CacheClearAnimationPolicy.swift` | 缓存清理进度（已完成/总数钳制、完成标记、释放容量与正在准备清理文案） |
| `settings/ui/CacheClearDonut.kt` | `Features/Settings/CacheClearDonutPolicy.swift` | 缓存清理环形图（浅/深 9 色分类色板、完成渐变与着色轮换重排） |
| `settings/ui/MaterialAboutContent.kt` | `Features/Settings/MaterialAboutContentPolicy.swift` | Material 关于页（版本号与复制、开源许可/项目主页入口、圆形图标与自适应宽度） |
| `settings/ui/MiuixAboutContent.kt` | `Features/Settings/MiuixAboutContentPolicy.swift` | Miuix 关于页（标题区 52% 屏高钳制 280..520dp、7 秒渐变循环与相位） |
| `settings/ui/SettingsComponents.kt` | `Features/Settings/SettingsComponentsPolicy.swift` | 设置模糊强度组件（三档选项顺序与三档副标题文案） |
| `settings/ui/SettingsGlassChoicePopup.kt` | `Features/Settings/SettingsGlassChoicePopupPolicy.swift` | 设置页玻璃选择弹窗宿主（不可用直出内容；独立底栏避让默认 0） |
| `settings/ui/SettingsOpaqueSurfaceHost.kt` | `Features/Settings/SettingsOpaqueSurfaceHostPolicy.swift` | 设置页不透明视觉衬底（动态壁纸不叠加；静态壁纸回放根录制） |
| `settings/ui/SettingsPageScaffold.kt` | `Features/Settings/SettingsPageScaffoldPolicy.swift` | 设置页脚手架（滚动内边距合成、24dp/32dp 阈值与二级页返回不含父级文字胶囊） |
| `settings/ui/SettingsPinnedChromeLayout.kt` | `Features/Settings/SettingsPinnedChromeLayoutPolicy.swift` | 顶部固定区与列表分层；留白参与列表滚动，视口仍覆盖顶部供模糊采样 |
| `settings/ui/SettingsSections.kt` | `Features/Settings/SettingsSectionsPolicy.swift` | 设置分区（详情入口模型、57 个根分类动作键与 35 个根状态字段） |
| `settings/update/AppBuildVerificationPolicy.kt` | `Features/Settings/AppBuildVerificationPolicy.swift` | 构建校验状态（VERIFIED/LIKELY_VERIFIED/UNVERIFIED；commit/workflow/release tag/APK SHA-256/attestation） |
| `settings/update/AppBuildVerificationRuntime.kt` | `Features/Settings/AppBuildVerificationRuntime.swift` | 构建溯源信息、安装包 SHA-256 流式计算与按源路径缓存 |
| `settings/update/AppUpdateAssetSelectionPolicy.kt` | `Features/Settings/AppUpdateAssetSelectionPolicy.swift` | APK 资产优先级选择与 SHA-256 期望值解析 |
| `settings/update/AppUpdateChecker.kt` | `Features/Settings/AppUpdateCheckerPolicy.swift` | 应用更新检查（Release API、6/8/15s 超时、APK/元数据资产、版本号优先与预发布过滤） |
| `settings/update/AppUpdateDialogHost.kt` | `Features/Settings/AppUpdateDialogHostPolicy.swift` | 更新弹窗（发布/测试 URL、5 状态主按钮与状态文本、进行中判定、主次按钮显隐、SHA-256 校验与未知来源/镜像提示） |
| `settings/update/AppUpdateDialogVisualPolicy.kt` | `Features/Settings/AppUpdateDialogVisualPolicy.swift` | 深色主题高对比文本与更新弹窗滚动区最大高度 |
| `settings/update/AppUpdateDownloadState.kt` | `Features/Settings/AppUpdateDownloadState.swift` | 应用更新下载状态机与进度计算 |
| `settings/update/AppUpdateDownloadWorker.kt` | `Features/Settings/AppUpdateDownloadWorkerPolicy.swift` | 应用更新下载 Worker（唯一任务名、联网约束、30s 退避重试、进度与取消停止） |
| `settings/update/AppUpdateDownloader.kt` | `Features/Settings/AppUpdateDownloaderPolicy.swift` | APK 更新下载缓存目录、URL/文件名校验、超时参数、进度与结果状态 |
| `settings/update/AppUpdateInstallPolicy.kt` | `Features/Settings/AppUpdateInstallPolicy.swift` | Android 8+ 未知来源安装权限跳转判定 |
| `settings/update/AppUpdateInstaller.kt` | `Features/Settings/AppUpdateInstallerPolicy.swift` | APK 安装动作（Android O+ 未知来源权限、缺失文件提示、URI 读权限授权） |
| `settings/update/AppUpdateMirrorPolicy.kt` | `Features/Settings/AppUpdateMirrorPolicy.swift` | 更新镜像前缀归一化、资产 URL 镜像拼接与 SHA-256 校验 |
| `settings/update/AppUpdateMirrorUi.kt` | `Features/Settings/AppUpdateMirrorUiPolicy.swift` | 更新镜像设置（镜像列表、选中项、自定义地址 http(s) 校验、测速与保存） |
| `settings/update/AppUpdateReleaseNotesPolicy.kt` | `Features/Settings/AppUpdateReleaseNotesPolicy.swift` | 更新说明空占位与标题/分割线/无序/有序列表/段落块解析 |
| `settings/update/AppUpdateUiPolicy.kt` | `Features/Settings/AppUpdateUiPolicy.swift` | 更新弹窗模式、自动检查副标题与入口自动检查条件 |
| `settings/update/Material3AppUpdateDialog.kt` | `Features/Settings/Material3AppUpdateDialogPolicy.swift` | Material3 应用更新弹窗（版本与更新日志、下载进度、安装按钮可用性、失败重试） |
| `settings/update/MiuixAppUpdateDialog.kt` | `Features/Settings/MiuixAppUpdateDialogPolicy.swift` | Miuix 更新弹窗兼容入口（收口统一 Material3 弹窗；按主题与弹窗玻璃开关分派 Miuix/玻璃/MD3） |
| `settings/webdav/WebDavAutoBackupWorker.kt` | `Features/Settings/WebDavAutoBackupPolicy.swift` | WebDAV 自动备份跳过/成功/IO 重试/其他失败结果与唯一任务名、网络约束 |
| `settings/webdav/WebDavBackupAutoSchedulePolicy.kt` | `Features/Settings/WebDavBackupAutoSchedulePolicy.swift` | WebDAV 自动备份 24h 间隔/2h 弹性与配置完整性判断 |
| `settings/webdav/WebDavBackupPolicy.kt` | `Features/Settings/WebDavBackupPolicySpec.swift` | WebDAV 备份策略（快照名正则、PROPFIND 块解析、保留 5/7/15/30/0、目录探测 200/207/404、401/403 文案与 URL/目录/文件名归一） |
| `settings/webdav/WebDavBackupScreen.kt` | `Features/Settings/WebDavBackupScreenPolicy.swift` | WebDAV 设置页（配置就绪 isComplete、三编辑模式、五文案键、忙碌禁用、作用域至少 1 项、列表空/错误条件、恢复与删除后刷新） |
| `settings/webdav/WebDavBackupService.kt` | `Features/Settings/WebDavBackupServicePolicy.swift` | WebDAV 备份服务（15/20/20s 超时、上传 200/201/204 与删除 200/202/204/404、本地与远端恢复项数为 0 的报错、读取 8192 缓冲超限、清理无视失败） |
| `settings/webdav/WebDavBackupStore.kt` | `Features/Settings/WebDavBackupStorePolicy.swift` | WebDAV 备份存储（preferences 名与 6 键、默认值、用户名 trim、密码原样与 0..100 钳制） |
| `settings/webdav/WebDavBackupViewModel.kt` | `Features/Settings/WebDavBackupViewModelPolicy.swift` | WebDAV 备份 ViewModel（状态默认值、sameRemote 四字段比较与快照清空、范围至少 1 项、忙碌与不限保留份数文案、导出/校验/恢复文案与重启标记复位） |
| `share/ContentDynamicShareSheet.kt` | `Features/Share/ContentDynamicShareSheetPolicy.swift` | 内容转发到动态面板（@ 提及编辑、字数上限 1000、发送中禁用与草稿清理） |
| `share/ContentMessageShareSheet.kt` | `Features/Share/ContentMessageShareSheetPolicy.swift` | 内容分享给消息好友面板（好友列表、搜索过滤、多选上限 10、发送与登录门槛） |
| `share/ContentSharePayload.kt` | `Features/Share/ContentSharePayload.swift` | 分享身份/展示数据冻结、位置 URL 拼接与直播间分享卡片 |
| `share/ContentShareSheet.kt` | `Features/Share/ContentShareSheetPolicy.swift` | 内容分享面板（标题/链接/摘要载荷、复制提示、系统分享、外部文本拖拽、锚点形变与回退） |
| `share/ReplyShareContext.kt` | `Features/Share/ReplyShareContext.swift` | 评论所在内容身份与各业务类型分享 URL 构建 |
| `share/ShareImageDocument.kt` | `Features/Share/ShareImageDocumentModels.swift` | 评论/动态分享图片文档模型与块装配（作者/文本/图片/投票/卡片/转发防环） |
| `share/ShareImagePreviewContainer.kt` | `Features/Detail/ShareImagePreviewContainerPolicy.swift` | 分享图片预览容器（锚点相对边界、双页进度矩形插值、点击收起、裁切到视口） |
| `share/ShareImagePreviewSheet.kt` | `Features/Share/ShareImagePreviewSheetPolicy.swift` | 分享图片预览面板（分页预览、当前页、保存分享、预测性返回兼容与外部拖拽） |
| `share/ShareImageRenderer.kt` | `Features/Share/ShareImageRendererPolicy.swift` | 分享图片分页导出（按页高分页不截断正文、预览保存分享共用文件、页脚深色主题与临时目录） |
| `share/ShareRichTextTools.kt` | `Features/Share/ShareRichTextToolsPolicy.swift` | 发布转发共用富文本工具（@ 提及与话题保留展示文字与资源身份、表情插入、启用门控与防抖） |
| `space/CollectionDetailPagingSource.kt` | `Features/Discover/CollectionDetailPagingSourcePolicy.swift` | 收藏夹详情分页（最早优先从末页向前；随机漫游洗牌 2 页批预加载并去重） |
| `space/FavoriteDetailPolicy.kt` | `Features/Space/FavoriteDetailPolicy.swift` | 收藏夹详情排序枚举与最后服务器页数 |
| `space/FavoriteResourceOrderDialog.kt` | `Features/Space/FavoriteResourceOrderDialogPolicy.swift` | 收藏夹排序弹窗（VM 键与身份门控、保存回传、列表高 clamp(h-360,64,420)、orderKey 键、拖动 4dp 阴影、上下移与无障碍动作门控） |
| `space/FavoriteResourceOrderPolicy.kt` | `Features/Space/FavoriteResourceOrderPolicy.swift` | 收藏内容排序移动与批量排序 payload 生成 |
| `space/FavoriteResourceOrderViewModel.kt` | `Features/Space/FavoriteResourceOrderViewModelPolicy.swift` | 收藏资源排序（orderKey dirty、加载/翻页/移动/保存门控与归属/变化/空页/重复/无效身份五类校验文案） |
| `space/SeasonSeriesDetailViewModel.kt` | `Features/Discover/SeasonSeriesDetailViewModelPolicy.swift` | 合集/系列详情（4 类收藏判定、collection:type:id 分组键与下载/复制/管理门控） |
| `space/SpaceArticlePresentationPolicy.kt` | `Features/Space/SpaceArticlePresentationPolicy.swift` | 空间专栏统计文本、Opus 封面框/封面选择/标题行数、文集计数与卡片角标统计 |
| `space/SpaceBannerFusionEffect.kt` | `Features/Discover/SpaceBannerFusionEffectPolicy.swift` | 空间头图融合效果（与列表共用滚动进度、圆角裁切、窗口坐标对齐与降动效降级） |
| `space/SpaceBannerPullConnection.kt` | `Features/Discover/SpaceBannerPullConnectionPolicy.swift` | 空间轮播头图下拉（橡胶系数 0.78、超 50% 最大下拉展开全图预览、220ms 交接保持、回弹） |
| `space/SpaceChargeBadgePolicy.kt` | `Features/Space/SpaceChargeBadgePolicy.swift` | 空间视频充电专属角标判定 |
| `space/SpaceCollectionPreview.kt` | `Features/Discover/SpaceCollectionPreviewPolicy.swift` | 合集预览仅对可见项触发回调；季度归档迟到短结果不覆盖较长列表，空结果记为已加载 |
| `space/SpaceContributionPagingSource.kt` | `Features/Discover/SpaceContributionPagingPolicy.swift` | 空间投稿分页按 itemKey 去重、fresh 为空即终止并推进页码 |
| `space/SpaceDynamicLoadPolicy.kt` | `Features/Discover/SpaceDynamicLoadPolicy.swift` | 空间动态展示态、搜索补拉、分页去重合并与可搜索纯文本构造 |
| `space/SpaceDynamicNavigationPolicy.kt` | `Features/Discover/SpaceDynamicNavigationPolicy.swift` | 空间动态/专栏点击目标解析（转发外层优先、已知 cv 号优先于 opus 跳转链接） |
| `space/SpaceHeaderPresentationPolicy.kt` | `Features/Space/SpaceHeaderPresentationPolicy.swift` | 空间头部关注按钮文案、置顶栏渐隐、Banner 缩放/模糊与触感档位 |
| `space/SpaceLoadPolicy.kt` | `Features/Discover/SpaceLoadPolicy.swift` | 空间加载策略（搜索范围、聚合卡视频 id 回退、最早/最新分页与反转、共享过渡键与 980/1280/720dp 宽度） |
| `space/SpaceLoadingSkeleton.kt` | `Features/Discover/SpaceLoadingSkeletonPolicy.swift` | 空间主页加载骨架（头部比例、头像占位、投稿网格条数与身份锚点对齐） |
| `space/SpaceMainTabsHost.kt` | `Features/Discover/SpaceMainTabsPolicy.swift` | 空间主页 Tab 根节点同帧同步锚点（onPlaced/onDetach 触发同级玻璃主栏重放） |
| `space/SpaceMemberGuardViewModel.kt` | `Features/Discover/SpaceMemberGuardStatePolicy.swift` | UP 主大航海列表状态（刷新重置分页、领奖台取前三、加载更多门控、失败文案） |
| `space/SpaceOpusWaterfallCard.kt` | `Features/Discover/SpaceOpusWaterfallCardPolicy.swift` | 空间图文瀑布流卡（封面比例、标题摘要行数、统计、文字阴影遮罩与无障碍描述） |
| `space/SpacePlaybackPolicy.kt` | `Features/Discover/SpacePlaybackPolicy.swift` | 空间收藏管理权限、合集是否还有更多、空间视频外部播放列表与观看定位 |
| `space/SpaceProfileEnhancementPolicy.kt` | `Features/Discover/SpaceProfileEnhancementPolicy.swift` | 空间主/投稿/次级 Tab 结构、内容状态壳与次级切换项生成 |
| `space/SpaceProfileExtras.kt` | `Features/Discover/SpaceProfileExtrasPolicy.swift` | 空间资料补充区（置顶快捷方式、头像统计展示、额外入口与确认弹窗） |
| `space/SpaceRealNameDialog.kt` | `Features/Discover/SpaceRealNameDialogPolicy.swift` | 空间实名认证弹窗（从 bilibili://space/realname/<mid> 解析 ID，类型回退与加载状态） |
| `space/SpaceScreen.kt` | `Features/Space/SpaceScreenSpecPolicy.swift` | UP 空间页（轮播 4000ms、课堂行 contentType、粉丝管理 VM key fan_management_{mid} 与身份校验、移除粉丝确认与返回刷新标记、排序图标映射、贡献布局支持子页签、反馈空串过滤、目标视频高亮、主 Tab 内边距 6/2dp） |
| `space/SpaceScrollPolicy.kt` | `Features/Space/SpaceScrollPolicy.swift` | 空间顶部吸顶条件、头部收尾进度与分页头部对齐 |
| `space/SpaceSelectionChipColorPolicy.kt` | `Features/Discover/SpaceSelectionChipColorPolicy.swift` | 空间筛选芯片与关注按钮配色（已关注/本人中性，未关注实心主色 CTA） |
| `space/SpaceShopCard.kt` | `Features/Discover/SpaceShopCardPolicy.swift` | 空间商品卡片标题/标签/价格可见性、6dp 圆角与外部 Web 跳转门控 |
| `space/SpaceSupporterPolicy.kt` | `Features/Space/SpaceSupporterPolicy.swift` | 空间头部充电/大航海支持者分组与前 3 头像展示数据 |
| `space/SpaceSupporterScreens.kt` | `Features/Discover/SpaceSupporterScreensPolicy.swift` | UP 主充电排行页（全部=-1 的档位标签、档位成员数、空/错态与初始总数） |
| `space/SpaceTabChromePolicy.kt` | `Features/Discover/SpaceTabChromePolicy.swift` | 空间主 Tab/投稿 Tab/次级切换段控样式、投稿工具栏自适应与拖动滚动增量 |
| `space/SpaceUpowerRankViewModel.kt` | `Features/Space/SpaceUpowerRankViewModelPolicy.swift` | UP 主充电排行（等级页签与全部 null、切级清空重载、旧响应丢弃、elec 回退映射与请求参数/错误回退） |
| `space/SpaceVideoPagingSource.kt` | `Features/Discover/SpaceVideoPagingPolicy.swift` | 空间视频分页键/页块、按 bvid（缺省 aid）去重与首屏种子接续 |
| `space/SpaceViewModel.kt` | `Features/Space/SpaceViewModelPolicy.swift` | 个人空间 ViewModel（九子页签、Success 状态 45+ 字段与默认值 selectedTid 0/PUBDATE/分页与加载标记、音频分页 30、加载更多门控、关注列表显隐、翻页与资料操作门控） |
| `space/SpaceWebVideosScreen.kt` | `Features/Space/SpaceWebVideosScreenPolicy.swift` | 空间网页投稿（排序图标映射、合集与非合集排序项、距尾 3 项 append、翻页三按钮门控与页码文案、360dp 自适应网格、刷新条件与排序匹配） |
| `space/SpaceWebVideosViewModel.kt` | `Features/Discover/SpaceWebVideosStatePolicy.swift` | 空间网页投稿列表状态（每页 30 条、总页数与是否有更多、标签排序、加载错误与修订号） |
| `story/StoryFeedPolicy.kt` | `Features/Story/StoryFeedPolicy.swift` | 故事流 aid/bvid/id 身份去重、合并与续页 aid 推导；已通过 storyFeedItems 接入 StoryModel 加载与去重 |
| `story/StoryFeedSession.kt` | `Features/Story/StoryFeedSessionPolicy.swift` | 故事流续播（进程内按账号隔离的单一续播快照：claim/save/clear、TTL、来源与显示 ID） |
| `story/StoryScreen.kt` | `Features/Story/StoryScreenSpecPolicy.swift` | 竖屏故事流外壳（种子条件、偏好就绪才启动/停流、回活跃重启、事件分发与投币震动匹配、加载/筛选/错误/空/分页五态） |
| `story/StoryViewModel.kt` | `Features/Story/StoryViewModelPolicy.swift` | 刷视频 ViewModel（状态默认值、账号作用域键、竖屏过滤注入与清理停止语义） |
| `tile/BackgroundAudioTileService.kt` | `Features/Audio/BackgroundAudioTilePolicy.swift` | 后台听视频快捷磁贴（播放态图标切换、点击播放暂停、隐私锁拦截、超时提示与取消透传） |
| `tile/IncognitoModeTileService.kt` | `Features/Settings/IncognitoModeTilePolicy.swift` | 无痕模式快捷磁贴（一键切换不记历史、同步独立音频进程、锁屏需解锁、重复点击取消旧任务） |
| `tile/QuickSettingsTilePolicy.kt` | `Features/Settings/QuickSettingsTilePolicy.swift` | 音频/无痕快捷开关展示状态、副标题与内容描述 |
| `video/OfficialVideoCardTransitionPolicy.kt` | `Features/Detail/OfficialVideoCardTransitionPolicy.swift` | 官方共享元素 WINDOW/SCREEN 坐标解析、返回动画类型白名单与返回计划 |
| `video/OplusVideoCardTransition.kt` | `Features/Detail/OplusVideoCardTransitionPolicy.swift` | OPPO 旧无缝窗口协议适配（管理器存在性判定、view_seamless_open、卡片像素与几何提供、反射失败回退） |
| `video/RoundedVideoCardTransition.kt` | `Features/Detail/RoundedVideoCardTransitionPolicy.swift` | 圆角窗口协议适配（仅用已确认接口签名、不绕过系统准入、缺失协议时回退） |
| `video/SystemVideoCardTransition.kt` | `Features/Detail/SystemVideoCardTransitionPolicy.swift` | 系统卡片转场能力（STANDARD 不可用、系统窗口判定与 EXTRA_SESSION 协议键） |
| `video/VideoActivity.kt` | `Features/Detail/VideoActivityPolicy.swift` | 视频播放页窗口（导航卡托管条件、相邻窗口标记、官方卡会话 extra 与根返回三条件） |
| `video/VideoActivityLauncher.kt` | `Features/Player/VideoActivityLauncherPolicy.swift` | 独立视频窗口启动（相邻窗口参数、父会话键、每 Activity 在途任务取消、转场与方向应用） |
| `video/VideoDetailOpeningSeed.kt` | `Features/Detail/VideoDetailOpeningSeedPolicy.swift` | 详情开场种子（复用整卡像素但播放器只读封面区域；标题/信息面仅属窗口转场；bvid 与点击时间窗口匹配） |
| `video/VideoOpenRequest.kt` | `Features/Player/VideoOpenRequest.swift` | 视频入口模型、系统卡片转场竖屏修正与字典序列化 |
| `video/VivoVideoCardTransition.kt` | `Features/Detail/VivoVideoCardTransitionPolicy.swift` | vivo/iQOO OneShot 窗口协议适配（品牌判定、窗口坐标、开始结束回调记录与反射失败回退） |
| `video/ambient/AmbientEnvironment.kt` | `Features/Player/AmbientEnvironment.swift` | 环境光节能/严重状态判定（省电/低电量/热状态阈值） |
| `video/ambient/AmbientFrameController.kt` | `Features/Player/AmbientFrameControllerPolicy.swift` | 环境光帧控制器（源捕获与 PixelCopy 不取消、失败 3 次退避 2000ms 否则 100ms、移动重采 16ms、GPU 模糊 API34 锁回退、透明度 0.30 与转场 120ms、绑定释放门控） |
| `video/ambient/AmbientFramePolicy.kt` | `Features/Player/AmbientFramePolicy.swift` | 环境光设置/采样尺寸与间隔、像素黑边分析、模糊核与静态帧判定 |
| `video/ambient/AmbientGpuBlurPolicy.kt` | `Features/Detail/AmbientGpuBlurPolicy.swift` | 氛围光晕 GPU 模糊 API 门控、裁剪钳制、全帧判定与边缘延伸参数 |
| `video/ambient/AmbientPlayerBinding.kt` | `Features/Detail/AmbientPlayerBindingPolicy.swift` | 环境光播放器绑定（前台/非排除/非 HDR/非 Anime4K/首帧就绪条件与捕获节流） |
| `video/ambient/PlayerAmbientGlow.kt` | `Features/Detail/PlayerAmbientGlowPolicy.swift` | 播放器氛围光（33.3ms 帧步进、200ms 失败淡出、0.16 全屏采样与 8 边几何） |
| `video/ambient/PlayerAmbientLayout.kt` | `Features/Detail/PlayerAmbientLayoutPolicy.swift` | 环境光宿主复用、全屏不绘制内联光晕、内联播放器窗口坐标与无底部空白 |
| `video/ambient/PortraitAmbientLight.kt` | `Features/Detail/PortraitAmbientLightPolicy.swift` | 竖屏/直播无外部采样宿主；玻璃可独立请求底图，不开启额外氛围光 |
| `video/annotation/VideoFrameAnnotationPolicy.kt` | `Features/Detail/VideoFrameAnnotationPolicy.swift` | 画面批注调色板、指针悬停预览条件与笔压线宽 0.65–1.55x |
| `video/annotation/VideoFrameAnnotationSheet.kt` | `Features/Detail/VideoFrameAnnotationSheetPolicy.swift` | 画面批注弹层（默认线宽比 0.011、图片变更清笔画与回收位图、撤销/清空、保存与写入笔记门控、笔压线宽公式、橡皮擦与手写笔侧键切换） |
| `video/clip/VideoClipStudioPolicy.kt` | `Features/Video/VideoClipStudioPolicy.swift` | 截取时长 1–60s、初始 15s 范围、范围归一化、导出格式与安全文件名/时间标签 |
| `video/clip/VideoClipStudioSheet.kt` | `Features/Video/VideoClipStudioSheetPolicy.swift` | 片段剪辑弹层（有效时长/源判定、起终点拖拽互斥与最长最短牵引、秒级触感、进度 0..100、导出按钮门控、系统分享与取消/失败文案） |
| `video/clip/VideoClipTransformerEngine.kt` | `Features/Detail/VideoClipTransformerEnginePolicy.swift` | 视频片段导出引擎（起止区间 >=1s 校验、进度、取消、保存相册与失败原因） |
| `video/companion/ActiveDetailPlayerViewRegistry.kt` | `Features/Player/ActiveDetailPlayerViewRegistry.swift` | 主线程弱引用当前详情播放器视图 |
| `video/companion/AiVideoCompanionHost.kt` | `Features/Detail/AiVideoCompanionHostPolicy.swift` | AI 视频伴侣宿主句柄（插件启用且有活跃播放器才可用；打开聚焦；捕获帧/跳转/追加笔记草稿） |
| `video/companion/CompanionInsightLoader.kt` | `Features/Detail/CompanionInsightLoaderPolicy.swift` | 伴侣洞察加载（分段并发上限 4、内容过滤规则、账号作用域缓存与取消透传） |
| `video/companion/CompanionInsightPreview.kt` | `Features/Detail/CompanionInsightPreviewPolicy.swift` | 伴侣洞察预览（端点提示、时间戳格式化、选择洞察、无障碍实时区域） |
| `video/companion/CompanionInsights.kt` | `Features/Detail/CompanionInsightsPolicy.swift` | 伴侣洞察类型（评论总结/观点对照/弹幕梗解释/弹幕高能）、目标身份与弹幕峰值结构 |
| `video/companion/VideoCompanionSnapshotModels.kt` | `Features/Player/VideoCompanionSnapshotModels.swift` | 陪伴播放章节切分（标记/300s 分段）、轨道与播放快照模型 |
| `video/companion/VideoFreeAiChatController.kt` | `Features/Detail/VideoFreeAiChatControllerPolicy.swift` | 视频伴读自由聊天（4 态回合、10000 字符/10 轮/4 条裁剪、5 分钟锚点、时间戳最多 8 个与居中字幕节选） |
| `video/companion/VideoFreeAiChatSheet.kt` | `Features/Detail/VideoFreeAiChatSheetPolicy.swift` | 伴读聊天面板（防剧透 PEAKS、0.85 屏高、可见回合过滤倒序、发送门控与最近 6 回合 token 估算） |
| `video/controller/QualityManager.kt` | `Features/Player/QualityManagerPolicy.swift` | 清晰度选择与回退（13 档清晰度标签、由高到低回退链、最接近目标回退与未知档位占位） |
| `video/danmaku/BasDanmakuFilterPolicy.kt` | `Features/Detail/BasDanmakuFilterPolicy.swift` | BAS 弹幕显示判定（特殊弹幕开关、权重过滤、彩色过滤与屏蔽规则） |
| `video/danmaku/CommandDanmakuPolicy.kt` | `Features/Detail/CommandDanmakuPolicySpec.swift` | 指令弹幕（类型与投票种类、星级 2/4/6/8/10 首项保留、时长 3000/5000/8000、非可见指令忽略、旧版高级参数 0.5/0.1/20/0xFFD700/0.9、兜底文案与位置比例钳制） |
| `video/danmaku/CommunityDanmakuPackPolicy.kt` | `Features/Detail/CommunityDanmakuPackPolicy.swift` | 社区弹幕词包 ID 提取、JSON 解析（分页/详情/标签）与嵌套量词回溯风险拦截 |
| `video/danmaku/DanmakuAdaptiveContrastPolicy.kt` | `Features/Detail/DanmakuAdaptiveContrastPolicy.swift` | 弹幕自动对比度调色板、像素亮度采样与亮/暗背景迟滞判定 |
| `video/danmaku/DanmakuClickPolicy.kt` | `Features/Player/DanmakuClickPolicy.swift` | 同步弹幕点击命中测试数量上限 8000 |
| `video/danmaku/DanmakuCloudRuleSyncPolicy.kt` | `Features/Detail/DanmakuCloudRuleSyncPolicy.swift` | 云端弹幕屏蔽规则类型/CRC32/本地规则互转与新增/删除计算 |
| `video/danmaku/DanmakuConfig.kt` | `Features/Detail/DanmakuConfigPolicy.swift` | 弹幕配置默认值、渲染参数换算、显示区域/行数预算与滚动时长 |
| `video/danmaku/DanmakuContentSegments.kt` | `Features/Detail/DanmakuContentSegments.swift` | 弹幕文本与内嵌/房间表情标记分段匹配 |
| `video/danmaku/DanmakuExportCodec.kt` | `Features/Player/DanmakuExportCodecPolicy.swift` | 弹幕导出（XML/ASS 格式、模式 4/5/6/1 与字号/颜色/时间戳、ASS 轨道分配/4s-8s/滚屏估宽与颜色重排、文件名清洗与转义） |
| `video/danmaku/DanmakuKeywordFilterPolicy.kt` | `Features/Detail/DanmakuKeywordFilterPolicy.swift` | 弹幕屏蔽规则拆分（保留正则内逗号）、JSON/XML 导入、分区与关键词/正则/用户哈希匹配 |
| `video/danmaku/DanmakuManager.kt` | `Core/Danmaku/DanmakuManagerPolicy.swift` | 弹幕管理器（用户哈希 trim、本人判定 mid>0 且 hash 可转、加载门控 cid>0 且 cid/代际相等、会话键与身份隔离、本地发送键与去重合并、渲染层类型解析、加载超时 8s） |
| `video/danmaku/DanmakuMerger.kt` | `Features/Detail/DanmakuMerger.swift` | 按内容分组与固定时间窗口聚类合并重复弹幕并标记 xN 计数 |
| `video/danmaku/DanmakuNativePrototypePolicy.kt` | `Features/Player/DanmakuNativePrototypePolicy.swift` | 连续 3 次性能采样超阈值触发原生弹幕渲染实验 |
| `video/danmaku/DanmakuOverlayViewPolicy.kt` | `Features/Player/DanmakuOverlayViewPolicySpec.swift` | 弹幕覆盖策略（被动覆盖六项配置、黑边比例差 >0.02 判定、独立 Surface 需 API30..35 且排除六类条件、LTPO 帧率 0/30/60 与热档对齐规则） |
| `video/danmaku/DanmakuPlaybackSyncPolicy.kt` | `Features/Detail/DanmakuPlaybackSyncPolicy.swift` | 弹幕时间偏移/倍速换算、漂移同步节奏、播放状态/seek/前台恢复动作与显式重同步顺序 |
| `video/danmaku/DanmakuRenderPauseState.kt` | `Features/Player/DanmakuRenderPauseState.swift` | 按渲染目标临时暂停弹幕 |
| `video/danmaku/DanmakuSegmentWindowPolicy.kt` | `Features/Detail/DanmakuSegmentWindowPolicy.swift` | 6 分钟弹幕分段索引、相邻三段窗口、替换/请求/取消挂起窗口判定 |
| `video/danmaku/DanmakuSessionFactory.kt` | `Features/Detail/DanmakuSessionFactoryPolicy.swift` | 按播放身份复用弹幕会话、引用计数、空闲 15 秒释放与最多保留 2 个空闲会话 |
| `video/danmaku/DanmakuSettingsPolicy.kt` | `Features/Player/DanmakuSettingsPolicy.swift` | 弹幕默认透明度/字号/速度/显示区域/线高/合并窗口等常量与透明度归一化 |
| `video/danmaku/DanmakuTapAnchor.kt` | `Features/Detail/DanmakuTapAnchor.swift` | 弹幕局部命中边界换算为窗口坐标并裁剪到可见视口 |
| `video/danmaku/DanmakuTypeFilterPolicy.kt` | `Features/Detail/DanmakuTypeFilterPolicy.swift` | 普通/高级/合并弹幕类型与彩色/特殊开关过滤、白色 RGB 判定 |
| `video/danmaku/DanmakuViewportPolicy.kt` | `Features/Detail/DanmakuViewportPolicy.swift` | 弹幕视口有效性校验与竖屏上方留白带计算 |
| `video/danmaku/HotDanmakuPolicy.kt` | `Features/Detail/HotDanmakuPolicy.swift` | 高赞弹幕索引（15s 窗口、点赞>=10）、排序去重与最多 3 条宽度适配 |
| `video/danmaku/Probe.kt` | `Features/Detail/DanmakuProbePolicy.swift` | 纯表情弹幕位图缓存（4MB 字节上限 LRU、按表情键复用位图、内存回收清空） |
| `video/danmaku/WebMaskParser.kt` | `Features/Detail/WebMaskParser.swift` | WebMask 二进制索引（MASK 头/16 字节条目）与 GZIP 分块帧流解析 |
| `video/danmaku/WebMaskSvgGeometry.kt` | `Features/Detail/WebMaskSvgGeometry.swift` | SVG 矩阵变换、viewBox 适配、形状轮廓解析与几何装配 |
| `video/handoff/PlaybackHandoff.kt` | `Features/Player/PlaybackHandoff.swift` | 跨设备播放接力 V1 载荷、扩展字段编解码、回退 URL 与番剧会话登记表 |
| `video/haptics/OfficialVibrationTrackParser.kt` | `Features/Detail/OfficialVibrationTrackParser.swift` | 官方 .ahap / RichTap .he 振动轨道解析、包络/波形构建与时间线游标推进 |
| `video/haptics/OfficialVibrationTrackPlayer.kt` | `Features/Detail/OfficialVibrationTrackPlayerPolicy.swift` | 官方振动轨道播放（28ms 同步轮询/180ms 空闲轮询、18ms 瞬态事件、会话缓存、后台暂停与取消透传） |
| `video/interaction/InteractiveVideoChoicePolicy.kt` | `Features/Detail/InteractiveVideoChoicePolicy.swift` | 互动视频问题触发/轮询间隔/自动选择/倒计时与跳转动作解析 |
| `video/interaction/InteractiveVideoVariablePolicy.kt` | `Features/Detail/InteractiveVideoVariablePolicy.swift` | 互动视频变量表达式解析、条件求值与原生赋值动作执行 |
| `video/note/AiSummaryNoteDraftPolicy.kt` | `Features/Video/AiSummaryNoteDraftPolicy.swift` | AI 总结大纲转笔记块、草稿横幅与追加到已有笔记 |
| `video/note/VideoNoteContentCodec.kt` | `Features/Video/VideoNoteContentCodec.swift` | 视频笔记编辑器文档与 Delta JSON 编解码、纯文本/摘要/标签生成 |
| `video/note/VideoNoteEditorStatePolicy.kt` | `Features/Video/VideoNoteEditorStatePolicy.swift` | 视频笔记草稿未保存判定、主操作文案、纯函数式追加与可辨认撤销 |
| `video/note/VideoNoteEmotionPolicy.kt` | `Features/Video/VideoNoteEmotionPolicy.swift` | 视频笔记空态/保存反馈/冲突提示文案 |
| `video/note/VideoNoteModels.kt` | `Features/Video/VideoNoteModelsPolicy.swift` | 视频笔记模型（三块类型、4 加载状态、撤销/UI/公开预览默认值与 mm:ss 时间戳格式化） |
| `video/note/VideoNoteSharePolicy.kt` | `Features/Video/VideoNoteSharePolicy.swift` | 原有分享文案实现补充 isDraft 草稿头，对齐上游标题/正文/来源视频/链接 |
| `video/note/VideoNoteTagPolicy.kt` | `Features/Video/VideoNoteTagPolicy.swift` | 时间戳块编码为含 cid/status/index/seconds/pos 的 JSON 数组 |
| `video/note/VideoNoteVisibilityPolicy.kt` | `Features/Video/VideoNoteVisibilityPolicy.swift` | 视频笔记加载、卡片与正文显示条件 |
| `video/ocr/OnDeviceFrameOcrEngine.kt` | `Features/Detail/OnDeviceFrameOcrEnginePolicy.swift` | 端侧画面 OCR 错误文案归一化、识别块清洗去重、取消透传且不上传截图 |
| `video/ocr/VideoFrameOcrPolicy.kt` | `Features/Video/VideoFrameOcrPolicy.swift` | 画面 OCR（块 CRLF 归一/trim/去空行/换行拼接与 id 递增、双换行连接、三类失败文案） |
| `video/ocr/VideoFrameOcrSheet.kt` | `Features/Video/VideoFrameOcrSheetPolicy.swift` | 视频帧 OCR 弹层（高度 clamp(屏高*0.45,140,380)、识别重置与全选/失败清空、时间戳取整、块行 10/8 与选中 0.55 底色、复制与插入笔记动作） |
| `video/playback/audio/AudioStreamModels.kt` | `Features/Player/AudioStreamModels.swift` | 音频流候选/音质选项/选择决策模型与音质常量 |
| `video/playback/audio/AudioStreamSelectionPolicy.kt` | `Features/Player/AudioStreamSelectionPolicy.swift` | 音频流候选收集、音质选项排序、倍速兼容回退选择与音质控件展示 |
| `video/playback/audio/PremiumAudioPlaybackFailurePolicy.kt` | `Features/Player/PremiumAudioPlaybackFailurePolicy.swift` | Hi-Res 音质音频渲染器解码类失败判定 |
| `video/playback/coordinator/PlaybackCoordinator.kt` | `Features/Player/PlaybackCoordinator.swift` | 播完动作决策/执行、续播建议刷新与消费 |
| `video/playback/dash/InMemoryDashManifest.kt` | `Features/Player/InMemoryDashManifest.swift` | 内存 DASH 清单 URI 标识与可重复 open/read 的独立数据源 |
| `video/playback/loader/PlaybackLoadPreferences.kt` | `Features/Player/PlaybackLoadPreferencesPolicy.swift` | 单次加载请求复用的播放偏好模型与蓝牙 Hi-Res 路由音质门控 |
| `video/playback/loader/PlaybackLoadResult.kt` | `Features/Player/PlaybackLoadResult.swift` | 加载结果与请求/缓存进度组合映射 |
| `video/playback/loader/PlaybackLoader.kt` | `Features/Player/PlaybackLoaderPolicy.swift` | 播放加载请求配置与结果映射（默认画质/音质/编码偏好、起播意图、HDR/杜比支持） |
| `video/playback/loader/PlaybackRequest.kt` | `Features/Player/PlaybackRequest.swift` | 播放请求在途匹配、权益变更重试、进度 cid 解析与创建时语言/编码归一化 |
| `video/playback/next/NextWatchSuggestion.kt` | `Features/Player/NextWatchSuggestion.swift` | 即将播完 5 秒窗口判定、剩余秒数向上取整与下一集快照模型 |
| `video/playback/next/PiliPlaybackOrder.kt` | `Features/Player/PiliPlaybackOrder.swift` | 合集/分P按发布时间排序（缺失置后保持相对顺序）与最近 128 条反向播放状态 |
| `video/playback/policy/AdaptiveDashTrackPolicy.kt` | `Features/Player/AdaptiveDashTrackPolicy.swift` | 按画质模式/编码支持筛选视频轨、同编码保留多码率并挑选音频轨 |
| `video/playback/policy/EntryPlaybackHeadPrefetch.kt` | `Features/Player/EntryPlaybackHeadPrefetchPolicy.swift` | 进场等待起播许可期间为 HTTP/HTTPS 音视频轨规划头部字节预取目标 |
| `video/playback/policy/NextContinuationPreheater.kt` | `Features/Player/NextContinuationPreheaterPolicy.swift` | 下一集续播预热（结束前 25s 启动、时长至少 10s、留 1s 余量；按账号+源/目标去重） |
| `video/playback/policy/OnlineCountPolling.kt` | `Features/Player/OnlineCountPolling.swift` | 在线人数请求可见性过滤与 30 秒轮询 |
| `video/playback/policy/PlaybackAncillaryTaskPolicy.kt` | `Features/Player/PlaybackAncillaryTaskPolicy.swift` | 在线人数刷新/播放心跳发送条件、会话起始时间与快照节流 |
| `video/playback/policy/PlaybackPostLoadPlan.kt` | `Features/Player/PlaybackPostLoadPlan.swift` | 播放加载后任务延迟计划（登录额外刷新互动/关注 MID，在线人数 1.5s） |
| `video/playback/policy/PlaybackPowerPolicy.kt` | `Features/Player/PlaybackPowerPolicy.swift` | 按退出停止/后台音频/迷你播放器模式选择唤醒模式 |
| `video/playback/policy/PlaybackTransitionPolicy.kt` | `Features/Player/PlaybackTransitionPolicy.swift` | 切画质过渡位置容差 500ms 保持/释放与显示画质选择 |
| `video/playback/policy/PluginPollingPolicy.kt` | `Features/Player/PluginPollingPolicy.swift` | 插件 750ms/采样 5s 轮询间隔、位置更新 400ms 节流与任务循环 |
| `video/playback/policy/VideoAbLoopPolicy.kt` | `Features/Player/VideoAbLoopPolicy.swift` | A-B 循环点位/最小跨度判定、回跳条件、摘要与进度比例 |
| `video/playback/policy/VideoHdrPresentationPolicy.kt` | `Features/Player/VideoHdrPresentationPolicy.swift` | HDR 传输函数识别与高光裕度/弹幕亮度系数状态 |
| `video/playback/policy/VideoUiWorkPolicy.kt` | `Features/Detail/VideoUiWorkPolicy.swift` | 按媒体/令牌/分P/后台/消费者类型判定视频 UI 工作许可（可见/隐藏/过期） |
| `video/playback/resolver/NextPlaybackResolver.kt` | `Features/Player/NextPlaybackResolver.swift` | 外部队列屏蔽合集、顺序播放下一/上一来源、音频策略与导航目标 |
| `video/playback/session/PlaybackFirstFrameTracker.kt` | `Features/Player/PlaybackFirstFrameListener.swift` | 首帧渲染/已播放状态、启动 seek 重置与换集/空闲状态清理 |
| `video/playback/session/PlaybackHistorySession.kt` | `Features/Player/PlaybackHistorySession.swift` | 绑定媒体真正播放后才允许写历史、进度捕获与结束位置 |
| `video/playback/session/PlaybackLifecycleCoordinator.kt` | `Features/Player/PlaybackLifecycleCoordinator.swift` | 多窗口生命周期事件转发、暂停/恢复决策与页面级返回播放状态 |
| `video/playback/session/PlaybackReleaseScheduler.kt` | `Features/Player/PlaybackReleaseScheduler.swift` | 播放器释放前静默窗口/交互忙碌上限与下次检查延迟计算 |
| `video/playback/session/PlaybackSeekController.kt` | `Features/Player/PlaybackSeekController.swift` | 拖动中/待落位 seek 会话状态、进度锁定超时、过期交互取消与恢复尝试判定 |
| `video/playback/session/PlaybackSessionStore.kt` | `Features/Player/PlaybackSessionStore.swift` | 播放会话当前媒体/请求令牌/屏蔽编码/续播建议/完成动作状态存储 |
| `video/playback/session/PlaybackUserActionTracker.kt` | `Features/Player/PlaybackUserActionTracker.swift` | 播放/暂停用户动作是否已生效与是否收到响应判定 |
| `video/playback/session/PlayerHistorySessions.kt` | `Features/Player/PlayerHistorySessions.swift` | 跟随播放器对象共享同一 PlaybackHistorySession |
| `video/player/AudioBarReturnPolicy.kt` | `Features/Player/AudioBarReturnPolicy.swift` | 退出视频时音频条激活条件 |
| `video/player/AudioModePlaybackDiagnostics.kt` | `Features/Player/AudioModePlaybackDiagnosticsPolicy.swift` | 音频模式播放诊断格式与事件日志字段拼装 |
| `video/player/MiniPlayerManager.kt` | `Features/Detail/MiniPlayerManagerPolicy.swift` | 小窗管理器（通知 1002、防抖/提示/延迟 1500/1500/20000ms、应用内小窗与 PiP 门控、后台音频续播含听视频宿主与 PiP 过渡、导航按 bvid 判定、后台常量 5s/10s/120s、重优化与轨道/表面/缓存门控） |
| `video/player/PiliVideoContentActions.kt` | `Features/Detail/PiliVideoContentActionsPolicy.swift` | Pili 视频操作（稍后看/笔记/下载/封面门控与笔记时间戳 cid/分P索引/秒数） |
| `video/player/PlaybackMediaNotificationProvider.kt` | `Features/Detail/PlaybackMediaNotificationPolicy.swift` | 复用标准媒体通知与动作，保留应用外观和下一曲/播放/上一曲顺序 |
| `video/player/PlaybackNotificationColorPolicy.kt` | `Features/Player/PlaybackNotificationColorPolicy.swift` | 播放通知 colorized 门控、深色判定与通知主色来源选择 |
| `video/player/PlaybackPageOwnership.kt` | `Features/Player/PlaybackPageOwnership.swift` | 播放器身份引用计数与页面回收判定 |
| `video/player/PlaybackService.kt` | `Features/Detail/PlaybackServicePolicy.swift` | 播放服务前台通知（通知缺失回退、START/MEDIA_CONTROL 触发刷新、旧 startId 停止与频道 ID） |
| `video/player/PlaybackSuperIslandSharePolicy.kt` | `Features/Player/PlaybackSuperIslandSharePolicy.swift` | 小米 HyperOS 超级岛分享数据、设备判定与 miui.focus.param.media JSON |
| `video/player/PlayerBackgroundPlaybackSession.kt` | `Features/Player/PlayerBackgroundPlaybackSession.swift` | 按播放器/内容隔离的后台播放选择会话与注册表 |
| `video/player/PlayerKeyboardPolicy.kt` | `Features/Player/PlayerKeyboardPolicy.swift` | 播放器快捷键动作、重复规则、方向键步长、百分比定位与焦点稳定流程 |
| `video/player/PlaylistManager.kt` | `Features/Detail/PlaylistManagerPolicy.swift` | 播放列表管理（playlist_manager_state 持久化、SHUFFLE 恢复为 REPEAT_ALL+随机、线性上下曲与随机历史推进） |
| `video/player/PlaylistTransportPreferences.kt` | `Features/Player/PlaylistTransportPreferences.swift` | 队列播放模式保存值与运行值分离、请求版本与提交/恢复 |
| `video/policy/FavoriteFolderIdPolicy.kt` | `Features/Profile/FavoriteFolderIdPolicy.swift` | 收藏夹 media_id 优先 id 再回退 fid |
| `video/policy/ResumePlaybackPolicy.kt` | `Features/Player/ResumePlaybackPolicy.swift` | 分P/合集/季候选续播建议选择与提示去重键 |
| `video/policy/VideoDetailScrollCoordinator.kt` | `Features/Detail/VideoDetailScrollCoordinator.swift` | 详情页上滑折叠/下滑展开、进度、松手吸附与点击/滚动门控 |
| `video/postcard/VideoPostcardModels.kt` | `Features/Video/VideoPostcardModels.swift` | 台词明信片模板/草稿/渲染配置、文案清洗、邻近弹幕选择与笔记区块 |
| `video/postcard/VideoPostcardRenderer.kt` | `Features/Video/VideoPostcardRendererPolicy.swift` | 明信片渲染（宽 1200 与解码 1440、三模板分派、文件名清洗 40 字与时间戳、PNG 保存 PENDING 流程与 Pictures 路径、分享保留最近 4 个与 fileprovider 授权） |
| `video/postcard/VideoPostcardSheet.kt` | `Features/Video/VideoPostcardSheetPolicy.swift` | 明信片提示胶囊与编辑弹层（4500ms 自动消失、0.96 底色与 6dp 抬升、52x34 预览、三动作与 34/30 按钮、渲染防抖 160ms、0.88 屏高弹层、保存门控与成功/失败提示键） |
| `video/progress/PbpProgressPolicy.kt` | `Features/Detail/PbpProgressPolicy.swift` | pbp 进度 JSON 解析、归一化、热度密度分档、本地弹幕密度与山脊采样 |
| `video/screen/AudioModeCoverLayoutPolicy.kt` | `Features/Detail/AudioModeCoverLayoutPolicy.swift` | 音频模式封面样式/居中尺寸/页面翻转变换 |
| `video/screen/AudioModeMusicPlayer.kt` | `Features/Detail/AudioModeMusicPlayerPolicy.swift` | 听视频模式（曲目标题回退、分享标题、歌手解析与播放队列分 P/相关/歌单展开） |
| `video/screen/AudioModeRenderPolicy.kt` | `Features/Player/AudioModeRenderPolicy.swift` | 音频模式/画中画控制项显示策略 |
| `video/screen/AudioModeScreen.kt` | `Features/Detail/AudioModeScreenPolicy.swift` | 听视频页（四播放模式标签键与中文兜底、液态模式控件仅原生玻璃、模式轮转顺序、PiP 宽高比、睡眠定时起止与剩余、进度比例与 15s 跳转） |
| `video/screen/AudioModeSourcePolicy.kt` | `Features/Detail/AudioModeSourcePolicy.swift` | 听视频入口首屏 bvid/cid 匹配、Loading 后放行与在途切歌时跳过入口加载 |
| `video/screen/CollapsedPlayerControls.kt` | `Features/Detail/CollapsedPlayerControlsPolicy.swift` | 折叠播放器动作判定（重播/暂停/继续/立即播放）与叠加层播放态 |
| `video/screen/ContinuousPlayerTransitionPolicy.kt` | `Features/Detail/ContinuousPlayerTransitionPolicy.swift` | 连续全屏过渡相位/方向请求状态机 |
| `video/screen/DetailRelatedVisibility.kt` | `Features/Detail/DetailRelatedVisibility.swift` | 详情相关推荐等待偏好/隐藏/可见状态解析 |
| `video/screen/IntroReadingPosition.kt` | `Features/Detail/IntroReadingPositionState.swift` | 简介阅读位置记录、标题行内偏移换算与跨宿主恢复决策 |
| `video/screen/LargeScreenInWindowFullscreenMotion.kt` | `Features/Detail/LargeScreenInWindowFullscreenMotionPolicy.swift` | 大屏窗口内全屏动效（内联槽位直角、进出弹簧进度、变换原点与圆角保持 0） |
| `video/screen/LargeScreenVideoLayout.kt` | `Features/Detail/LargeScreenVideoLayoutSpecPolicy.swift` | 大屏视频详情布局（两栏阈值与播放器宽度、播放器高度比例、铰链回退与折叠侧栏、共享元素转场速度/圆角、共享元素直播门控、第二栏默认页签与分享宿主） |
| `video/screen/LargeScreenVideoLayoutPolicy.kt` | `Features/Detail/LargeScreenVideoLayoutPolicy.swift` | 大屏横屏/分栏/三栏/近方形布局几何与评论栏宽度预设 |
| `video/screen/LargeScreenVideoPlayerTransitionHost.kt` | `Features/Detail/LargeScreenVideoPlayerTransitionPolicy.swift` | 大屏视频转场（透明度钳制、1px 边界门槛、0.5px 原点阈值与 0.55 状态栏遮罩） |
| `video/screen/LargeScreenVideoReturnPolicy.kt` | `Features/Detail/LargeScreenVideoReturnPolicy.swift` | 大屏侧栏揭示宽度、返回媒体进度与返回后隐藏条件 |
| `video/screen/PlayerAutoRotateObserver.kt` | `Features/Detail/PlayerAutoRotateObserverPolicy.swift` | 播放器自动旋转观察（系统自动旋转开关、传感器角度、方向策略与全屏模式门控） |
| `video/screen/PlayerCollapseAutoPausePolicy.kt` | `Features/Detail/PlayerCollapseAutoPausePolicy.swift` | 下滑折叠自动暂停/展开恢复与布局折叠判定 |
| `video/screen/PlayerCollapseFlingConnection.kt` | `Features/Detail/PlayerCollapseFlingConnectionPolicy.swift` | 播放器折叠抛掷连接（未启用/范围无效返回原连接；400dp 阈值；降低动效不做空间动画） |
| `video/screen/PlayerCollapsePlaybackEffect.kt` | `Features/Detail/PlayerCollapsePlaybackPolicy.swift` | 收起/展开播放器自动暂停与恢复，手势代次防迟到恢复 |
| `video/screen/PortraitDetailPresentationPolicy.kt` | `Features/Detail/PortraitDetailPresentationPolicy.swift` | 竖屏内联详情/独立分页/全屏展示条件、动画规格、评论与折叠播放器交互门控 |
| `video/screen/PortraitInWindowFullscreenMotion.kt` | `Features/Detail/PortraitInWindowFullscreenMotionPolicy.swift` | 竖屏窗内全屏转场（12dp 圆角、进退场缩放、黑底/控件淡入曲线与宿主启用条件） |
| `video/screen/PortraitPagerEntryMotion.kt` | `Features/Detail/PortraitPagerEntryMotionPolicy.swift` | 竖屏分页入场运动（起点取进入前窗口坐标；按进度在源矩形与视口目标矩形间插值） |
| `video/screen/RelatedReadingPosition.kt` | `Features/Detail/RelatedReadingPositionPolicy.swift` | 简介/平板推荐列表独立测量，离开记录推荐行锚点、返回按重排后最近行恢复 |
| `video/screen/StackedPlayerViewport.kt` | `Features/Detail/StackedPlayerViewportPolicy.swift` | 平板详情堆叠播放器视口（折叠状态、暂停/全屏或画中画、嵌套滚动、动效门控） |
| `video/screen/TabletDanmakuChromeState.kt` | `Features/Detail/TabletDanmakuChromeState.swift` | 平板/大屏弹幕开关状态与切换结果（关闭时清空弹幕） |
| `video/screen/TabletOwnerUploadsPane.kt` | `Features/Detail/TabletOwnerUploadsPanePolicy.swift` | 平板 UP 主投稿分页（按 mid 加载、当前播放高亮、加载/错误重试/空态、每页 30 条） |
| `video/screen/TabletOwnerUploadsViewModel.kt` | `Features/Detail/TabletOwnerUploadsPolicy.swift` | 平板 UP 主投稿列表加载状态、账号切换取消与每页 30 条分页去重 |
| `video/screen/TabletVideoInfoEntrancePolicy.kt` | `Features/Detail/TabletVideoInfoEntrancePolicy.swift` | 平板视频信息入场动效按 MotionTier/系统减少动态效果选择规格 |
| `video/screen/TabletVideoLayout.kt` | `Features/Detail/TabletVideoLayoutSpecPolicy.swift` | 平板详情布局（六次级页签及文案键、默认页签按队列/合集回退、次级弹幕动作布局含尾边距与开关/图标尺寸、相关推荐显隐、发送按钮 40dp、玻璃激活色键、骨架项数） |
| `video/screen/TabletVideoLayoutPolicy.kt` | `Features/Detail/TabletVideoLayoutPolicy.swift` | 平板/折叠屏播放器布局比例、影院模式、次级面板模式与标签测量 |
| `video/screen/VideoCommentHeaderScroll.kt` | `Features/Detail/VideoCommentHeaderScroll.swift` | 评论浮动标题可见高度与标题淡出滚动进度计算 |
| `video/screen/VideoCommentPerformancePolicy.kt` | `Features/Detail/VideoCommentPerformancePolicy.swift` | 评论预加载阈值与播放/滚动时轻量渲染 |
| `video/screen/VideoCommentRefreshContainer.kt` | `Features/Detail/VideoCommentRefreshContainerPolicy.swift` | 评论区下拉刷新容器（下拉位移累积与阈值、松手触发刷新、回弹、指示器透明度与裁切） |
| `video/screen/VideoCommentScrollPositionEffects.kt` | `Features/Detail/VideoCommentScrollResetPolicy.swift` | 评论排序切换时重置详情/横屏列表滚动位置 |
| `video/screen/VideoCompanionPaneContext.kt` | `Features/Detail/VideoCompanionPaneContext.swift` | 大屏伴随分栏当前播放卡片高亮与连续切普通视频时复用详情宿主判定 |
| `video/screen/VideoContentDeferredLayout.kt` | `Features/Detail/VideoContentDeferredLayoutPolicy.swift` | 滚动驱动顶部留白/高度只在测量阶段读取；高度按父约束钳制 |
| `video/screen/VideoContentSection.kt` | `Features/Detail/VideoContentSectionPolicy.swift` | 详情分段（350ms 双击、<400dp 布局、液态 Dock 复用、切换 360/300ms、折叠进度与滚动消费） |
| `video/screen/VideoDetailBackPolicy.kt` | `Features/Detail/VideoDetailBackPolicy.swift` | 竖屏/横屏全屏/剧场/横屏评论/连续播放阶段下详情本地返回目标决策 |
| `video/screen/VideoDetailBodyUpdates.kt` | `Features/Detail/VideoDetailBodyUpdatesPolicy.swift` | 正文壳只接收评论标题投影与下载进度；回复/分页/点赞只由评论页消费 |
| `video/screen/VideoDetailCommentFraudOverlayAdapter.kt` | `Features/Detail/VideoDetailCommentFraudOverlayPolicy.swift` | 外部评论发送事件转发至评论 ViewModel（aid 为空不订阅）并挂载欺诈反馈宿主 |
| `video/screen/VideoDetailCommentStateScope.kt` | `Features/Detail/VideoDetailCommentStateGate.swift` | 仅当评论区 surface 已挂载时才读取完整评论/楼中楼载荷 |
| `video/screen/VideoDetailCommonOverlayAdapter.kt` | `Features/Detail/VideoDetailCommonOverlayAdapterPolicy.swift` | 详情通用浮层挂载（互动选择、投币弹窗内容键、外部播放队列 Sheet 展示） |
| `video/screen/VideoDetailCoverContentScale.kt` | `Features/Detail/VideoDetailCoverContentScale.swift` | 详情封面填充视口 ContentMode.fill |
| `video/screen/VideoDetailDomainEffects.kt` | `Features/Detail/VideoDetailDomainEffectsPolicy.swift` | 详情跨域接线（仅可见时消费主体快照与收藏事件；稍后再看来源 bvid 携带；种子转换） |
| `video/screen/VideoDetailDownloadOverlayAdapter.kt` | `Features/Detail/VideoDetailDownloadOverlayAdapterPolicy.swift` | 详情下载浮层适配（视频/音频/封面/字幕/弹幕下载项、登录门槛、清晰度与重复下载禁用） |
| `video/screen/VideoDetailEntryHost.kt` | `Features/Detail/VideoDetailEntryHostPolicy.swift` | 详情入场宿主（状态栏与刘海安全区、封面入场位移缩放、共享转场与全屏门控） |
| `video/screen/VideoDetailEntryLoadPolicy.kt` | `Features/Detail/VideoDetailEntryLoadPolicy.swift` | 详情入场过渡完成/播放就绪/超时 buffer 80ms 与播放器宿主挂载门控 |
| `video/screen/VideoDetailEntryReveal.kt` | `Features/Detail/VideoDetailEntryRevealPolicy.swift` | 详情入场展开时长（常规 150ms / 降动效 100ms；高度重定向从上次可见高度起步） |
| `video/screen/VideoDetailEntryTransitionObserver.kt` | `Features/Detail/VideoDetailEntryTransitionObserverPolicy.swift` | 详情入场转场完成判定（入口生命周期内锁存完成；兜底超时推导） |
| `video/screen/VideoDetailEntryWorkHandoff.kt` | `Features/Detail/VideoDetailEntryWorkHandoffPolicy.swift` | 转场后按帧错峰放行播放/评论/推荐；评论与推荐不等待视频首帧 |
| `video/screen/VideoDetailFavoriteFolderOverlayAdapter.kt` | `Features/Detail/VideoDetailFavoriteFolderOverlayPolicy.swift` | 详情收藏夹浮层仅可见时订阅并显示文件夹/加载/选中/保存状态 |
| `video/screen/VideoDetailFeedbackOverlayAdapter.kt` | `Features/Detail/VideoDetailFeedbackOverlayAdapterPolicy.swift` | 详情反馈浮层适配（可见性、IME 与安全区内边距、赞踩选择、提交禁用与错误提示） |
| `video/screen/VideoDetailInlineCollapseMotion.kt` | `Features/Detail/VideoDetailInlineCollapseMotionPolicy.swift` | 详情内联播放器折叠高度（折叠进度、顶部安全区、剧场舞台高度、共享返回展开） |
| `video/screen/VideoDetailInlineCollapseState.kt` | `Features/Detail/VideoDetailInlineCollapseStatePolicy.swift` | 详情内联折叠（120ms 信号空闲超时、评论隐藏暂停播放器开关与松手吸附） |
| `video/screen/VideoDetailInlineScrollRecovery.kt` | `Features/Detail/VideoDetailInlineScrollRecovery.swift` | 全屏退出停止残留滚动与空闲半页错位修正 |
| `video/screen/VideoDetailInputOverlayAdapter.kt` | `Features/Detail/VideoDetailInputOverlayAdapterPolicy.swift` | 详情输入浮层适配（状态栏内边距含隐藏场景、横竖屏、草稿发送与 IME 联动） |
| `video/screen/VideoDetailOverlayHost.kt` | `Features/Detail/VideoDetailOverlayHostPolicy.swift` | 视频详情覆盖层宿主（两页签 INTRO/COMMENTS、顶栏折叠 96dp 渐变范围、控制与锁屏门控、三态转场淡入滑入、长按倍速门控、亮度/音量手势分类、手势与面板高度比例） |
| `video/screen/VideoDetailParentUiSnapshot.kt` | `Features/Detail/VideoDetailParentUiSnapshotPolicy.swift` | 推荐行锚点重排恢复、父页 UI 快照与嵌套返回导航释放门控 |
| `video/screen/VideoDetailPhoneContent.kt` | `Features/Detail/VideoDetailPhoneContentPolicy.swift` | 手机详情正文可见性（导航入场/返回预览保活、竖屏直达抑制与骨架交接规则） |
| `video/screen/VideoDetailPhoneInlineLayout.kt` | `Features/Detail/VideoDetailPhoneInlineLayoutPolicy.swift` | 手机详情内联布局（同父全屏条件与 player/backdrop/body 三槽位） |
| `video/screen/VideoDetailPlatformEffectsHost.kt` | `Features/Detail/VideoDetailPlatformEffectsHostPolicy.swift` | 详情平台效果宿主（画中画安全纵横比与 Android 26+ 门槛、系统栏图标明暗、屏幕常亮） |
| `video/screen/VideoDetailPlatformPolicy.kt` | `Features/Detail/VideoDetailPlatformPolicy.swift` | 视频详情平台策略（共享元素形态 Book/Tabletop 排除与进入折叠后不再挂载、全屏保留播放位置 READY/BUFFERING、系统栏快照缺省回退与隐藏策略三态、方向请求与 API29 边到边） |
| `video/screen/VideoDetailPlaybackErrorNotice.kt` | `Features/Detail/VideoDetailPlaybackErrorNoticePolicy.swift` | 播放错误重试按钮可用性与文案选择 |
| `video/screen/VideoDetailPlaybackSessionEffects.kt` | `Features/Detail/VideoDetailPlaybackEventPolicy.swift` | 播放器 Toast 路由（恢复提示/点赞公告/2 秒弹窗）与本地弹幕回执校验 |
| `video/screen/VideoDetailPlayerSettingsOverlayAdapter.kt` | `Features/Detail/VideoDetailPlayerSettingsOverlayPolicy.swift` | 详情播放设置浮层适配（画质失败弹窗开关、诊断日志、全屏/竖屏/平板弹幕样式作用域） |
| `video/screen/VideoDetailPlayerTransitionHost.kt` | `Features/Detail/VideoDetailPlayerTransitionHostPolicy.swift` | 详情播放器连续转场（16dp 视口量化、退出横屏 GPU 帧 1..1.24 缩放与 0.18 控件淡出、内联高度取 min） |
| `video/screen/VideoDetailPortraitOverlayAdapter.kt` | `Features/Detail/VideoDetailPortraitOverlayAdapterPolicy.swift` | 竖屏详情浮层适配（封面待播放层、首帧淡出、全屏状态与暗色滤镜、覆盖层动画） |
| `video/screen/VideoDetailPresentationState.kt` | `Features/Detail/VideoDetailPresentationState.swift` | 详情页返回相位、内容初始页解析与视频/分P/页签/全屏/PiP/导航标志状态 |
| `video/screen/VideoDetailRenderContracts.kt` | `Features/Detail/VideoDetailRenderContractsPolicy.swift` | 详情渲染动作契约（清晰度、重载、CDN 切换/探测、音频模式、睡眠定时、切集意图与续播提示） |
| `video/screen/VideoDetailReturnCoverImage.kt` | `Features/Detail/VideoDetailReturnCoverImagePolicy.swift` | 详情返回封面图（圆角裁切、返回时使用封面占位、抑制全局占位与降级） |
| `video/screen/VideoDetailReturnLoadBudgetPolicy.kt` | `Features/Detail/VideoDetailReturnLoadBudgetPolicy.swift` | 已结算详情→列表返回运动预算与视觉相位（LiveMorph 不因性能降级为封面） |
| `video/screen/VideoDetailReturnMediaLayout.kt` | `Features/Detail/VideoDetailReturnMediaLayoutPolicy.swift` | 详情返回媒体布局（(morphDepth-0.9)/0.1 顶内边距、堆叠信息顶、槽位交接平移与 cover 变换） |
| `video/screen/VideoDetailReturnSourceCardChrome.kt` | `Features/Detail/VideoDetailReturnSourceCardChromePolicy.swift` | 详情返回源卡片装饰（裁剪优先录制边界、快照优先于 ViewInfo、播放 alpha 互补与密度钳制） |
| `video/screen/VideoDetailRouteCommentEffect.kt` | `Features/Detail/VideoDetailRouteCommentPolicy.swift` | 路由评论定位决策（命中根评论打开、未命中回退、加载中等待） |
| `video/screen/VideoDetailScreen.kt` | `Features/Detail/VideoDetailScreenRoutePolicy.swift` | 视频详情路由（全部参数默认值、已挂载 StateHolder 复用、跳过准备条件、入场占位与全屏判定、方向策略约束与回退预览玩家绑定） |
| `video/screen/VideoDetailScreenContent.kt` | `Features/Detail/VideoDetailScreenContentPolicy.swift` | 详情屏路由 sheet 宿主组合（过渡帧提供者、路由动效、全屏模式、背景透明度） |
| `video/screen/VideoDetailScreenStateHolder.kt` | `Features/Detail/VideoDetailScreenStateHolderPolicy.swift` | 详情状态宿主（连续播放器形变 240ms 常量、按剩余进度缩放与 11 项效果编排） |
| `video/screen/VideoDetailSessionPolicy.kt` | `Features/Detail/VideoDetailSessionPolicy.swift` | 播放器边界变化、返回/销毁状态、外部播放队列展示与评论链接路由 |
| `video/screen/VideoDetailSettledPlayerBounds.kt` | `Features/Detail/VideoDetailSettledPlayerBounds.swift` | 卡片过渡/连续形变期间冻结详情播放器边界判定 |
| `video/screen/VideoDetailSkeletonHandoff.kt` | `Features/Detail/VideoDetailSkeletonHandoffPolicy.swift` | 正文挂载许可与骨架保留判定（分栏独立交接） |
| `video/screen/VideoDetailStateHolderSections.kt` | `Features/Detail/VideoDetailStateHolderSectionsPolicy.swift` | 详情状态宿主分段（自动旋转/横屏评论面板/平板双栏与错误重试可见性） |
| `video/screen/VideoDetailTopBarActionPolicy.kt` | `Features/Detail/VideoDetailTopBarActionPolicy.swift` | 详情顶栏返回/主页动作选择 |
| `video/screen/VideoDetailTopOverscrollZoom.kt` | `Features/Detail/VideoDetailTopOverscrollZoomPolicy.swift` | 顶部过度滚动缩放（仅顶部下拉生效、缩放 1..1.12、松手弹簧复位与阈值触感） |
| `video/screen/VideoDetailTransitionHost.kt` | `Features/Detail/VideoDetailTransitionHostPolicy.swift` | 详情共享过渡宿主（共享边界启用、进度驱动圆角与缩放、背景填充与降动效直切） |
| `video/screen/VideoDetailTransitionPolicy.kt` | `Features/Detail/VideoDetailTransitionPolicySpec.swift` | 详情转场策略（源路由归一比较、视觉资产消费与源 chrome 绘制条件、原生封面覆盖 >1px、强制仅封面返回、封面接管延迟 0ms 与深度 0.82、评论页签索引 1、穿透恒 false） |
| `video/screen/VideoDetailWholeCardReturn.kt` | `Features/Detail/VideoDetailWholeCardReturnPolicy.swift` | 整卡返回像素快照几何兼容判定与交接透明度 |
| `video/screen/VideoFavoriteActionPolicy.kt` | `Features/Detail/VideoFavoriteActionPolicy.swift` | 长按/听视频始终开收藏夹选择，其余按快捷收藏设置分流 |
| `video/screen/VideoInitialPagePolicy.kt` | `Features/Detail/VideoInitialPagePolicy.swift` | 按请求 cid 查找初始分P索引 |
| `video/screen/VideoInputDiagnostics.kt` | `Features/Detail/VideoInputDiagnosticsPolicy.swift` | 输入诊断日志（只观察不消费；层挂载/卸载摘要；尺寸日志每 250ms 一条） |
| `video/screen/VideoNavigationCidPolicy.kt` | `Features/Detail/VideoNavigationCidPolicy.swift` | 视频导航选项键、全屏/横竖屏意图、目标 CID 与封面解析 |
| `video/screen/VideoOnlineCountVisibilityEffect.kt` | `Features/Detail/VideoOnlineCountVisibilityPolicy.swift` | 详情/竖屏页分别持有在线人数可见消费者，保留页退出不撤销当前页需求 |
| `video/screen/VideoUiWorkVisibility.kt` | `Features/Detail/VideoUiWorkVisibilityPolicy.swift` | UI 工作消费者只传播当前内容身份与需求回调；面板在自身窗口判断焦点 |
| `video/share/VideoShareAnchor.kt` | `Features/Detail/VideoShareAnchorPolicy.swift` | 同一详情页多个分享按钮各自测量并在点击时记录真实来源 |
| `video/share/VideoShareCardService.kt` | `Features/Detail/VideoShareCardServicePolicy.swift` | 视频分享卡片排版（1080 宽、56 内边距、28 圆角、标题最多 3 行、136 二维码与高度计算） |
| `video/share/VideoShareCoverService.kt` | `Features/Detail/VideoShareCoverServicePolicy.swift` | 分享封面准备（低画质关闭、空白封面跳过、按扩展名判 MIME、缓存文件经 FileProvider 分享） |
| `video/share/VideoShareFeedbackEvents.kt` | `Features/Share/VideoShareFeedbackEvents.swift` | 视频分享准备完成反馈事件通知 |
| `video/share/VideoShareMoreTargetsSheet.kt` | `Features/Detail/VideoShareMoreTargetsSheetPolicy.swift` | 视频分享更多目标面板（枚举可分享应用、排除自身、去重、导航栏内边距） |
| `video/share/VideoSharePolicy.kt` | `Features/Share/VideoSharePolicy.swift` | 视频分享负载/文案/卡片文件名/元信息行/目标应用/Activity 候选评分与首选好友入口 |
| `video/share/VideoShareSheet.kt` | `Features/Share/VideoShareSheetPolicy.swift` | 视频分享弹层（八分享目标键、分段控件玻璃/Miuix 判定、0.85 屏高、联系人上限 8 与全选、同时评论勾选、外部拖拽与 chooser 失败捕获、复制链接文案） |
| `video/share/VideoShareSheetMotion.kt` | `Features/Share/VideoShareSheetMotion.swift` | 横屏宽屏视频分享使用侧边弹层 |
| `video/share/VideoShareToDynamicDialog.kt` | `Features/Detail/VideoShareToDynamicDialogPolicy.swift` | 视频分享到动态时的内容分享载荷映射、呈现覆盖与反馈事件 |
| `video/share/VideoShareToFollowingDialog.kt` | `Features/Detail/VideoShareToFollowingDialogPolicy.swift` | 视频分享给关注的人/私信好友的呈现覆盖与成功回调 |
| `video/state/PlaybackNetworkDiagnostics.kt` | `Features/Player/PlaybackNetworkDiagnostics.swift` | 播放恢复时间线合并、请求 Range 分类与网络诊断报告生成 |
| `video/state/PlayerErrorRecoveryPolicy.kt` | `Features/Detail/PlayerErrorRecoveryPolicy.swift` | 播放错误恢复动作决策、网络/解码/超时错误识别 |
| `video/state/PlayerLifecyclePlaybackPolicy.kt` | `Features/Player/PlayerLifecyclePlaybackPolicy.swift` | 生命周期暂停/恢复意图、缓冲中保留恢复意图、播放原因清除与音量恢复判定 |
| `video/state/VideoDetailPlayerFactory.kt` | `Features/Detail/VideoDetailPlayerFactoryPolicy.swift` | 详情播放器统一默认策略（媒体音频属性、音频焦点、拔耳机暂停、快速 Seek、唤醒锁、解码诊断） |
| `video/state/VideoPlayerMetadata.kt` | `Features/Detail/VideoPlayerMetadata.swift` | 播放器媒体身份/标题/作者/封面元数据映射 |
| `video/state/VideoPlayerState.kt` | `Features/Player/VideoPlayerStatePolicy.swift` | 播放器状态与缓冲策略（通知 1001/通道/主题色、4MB/16MB/28MB/40MB 目标缓冲、按 Wi-Fi/低内存/弹性解析、早播上限随倍速换算加 250ms、前四分之一限流、无视频轨压到 4MB、直播与本地文件策略） |
| `video/subtitle/BiliSubtitlePolicy.kt` | `Features/Detail/BiliSubtitlePolicy.swift` | 字幕 URL 规范化/信任校验、轨道键、默认显示模式、文本定位与悬浮层挂载门控 |
| `video/subtitle/PiliSubtitleSession.kt` | `Features/Detail/PiliSubtitleSessionPolicy.swift` | Pili 字幕会话（按位置取当前字幕、双语/仅主/仅副/关闭、字号缩放、描边阴影与底部偏移） |
| `video/subtitle/PiliSubtitleTools.kt` | `Features/Subtitle/PiliSubtitleToolsPolicy.swift` | Pili 字幕工具（外部选中、SAF 保存门控与 bvid_cid_lang.srt 文档名） |
| `video/subtitle/SubtitleDocumentCodec.kt` | `Features/Subtitle/SubtitleDocumentCodec.swift` | 字幕文档格式/身份、正偏移换算、字节解码与 JSON/VTT/SRT 编解码 |
| `video/subtitle/SubtitleFeaturePolicy.kt` | `Features/Subtitle/SubtitleFeaturePolicy.swift` | 字幕功能开关 |
| `video/subtitle/SubtitleFontFile.kt` | `Features/Subtitle/SubtitleFontFilePolicy.swift` | 字幕字体导入校验（ttf/otf/ttc、32MB、非空、临时文件发布）与路径安全校验 |
| `video/subtitle/SubtitlePositionTimeline.kt` | `Features/Detail/SubtitlePositionTimeline.swift` | 字幕正偏移延后显示与句尾空窗保留位置时间线 |
| `video/subtitle/SubtitleToolsStore.kt` | `Features/Subtitle/SubtitleToolsStore.swift` | 字幕工具外观归一化与偏好读写 |
| `video/ui/VideoDetailShapes.kt` | `Features/Detail/VideoDetailShapesPolicy.swift` | 详情语义形状 token（Material 3 原生尺度 / Miuix 容器 token） |
| `video/ui/VideoFollowVisualPolicy.kt` | `Features/Detail/VideoFollowVisualPolicy.swift` | 关注/未关注与深浅色主题下按钮/文字/角标色调 |
| `video/ui/components/AnimatedGesturePercentText.kt` | `Features/Detail/AnimatedGesturePercentTextPolicy.swift` | 手势百分比文本动效（0..100 增减方向判定、触感、上下滑入淡出与弹簧） |
| `video/ui/components/Anime4KSettingsUi.kt` | `Features/Detail/Anime4KSettingsUiPolicy.swift` | Anime4K 画质增强设置（算法选项、预设标签、FSR 锐度滑杆步数取整、旁路原因提示） |
| `video/ui/components/AudioQualitySelectionMenu.kt` | `Features/Detail/AudioQualitySelectionMenuPolicy.swift` | 音质菜单与 Hi-Res/杜比徽章配色、选中判定与条目摘要 |
| `video/ui/components/BluetoothAvSyncCalibratorDialog.kt` | `Features/Detail/BluetoothAvSyncCalibratorDialogPolicy.swift` | 蓝牙音画同步校准（偏移 -500..500ms 步进 10ms 钳制、节拍周期、重置） |
| `video/ui/components/BottomInputBar.kt` | `Features/Detail/BottomInputBarPolicy.swift` | 评论输入栏（4.5:1 占位对比度回退、底部内边距分档、>=380dp 才显示操作按钮与 0.9/1.1 权重） |
| `video/ui/components/CelebrationAnimations.kt` | `Features/Detail/CelebrationAnimationsPolicy.swift` | 点赞爆发等庆祝动画（未降低动效与动画门控才播放；皮肤动态资源不可用回退系统图标） |
| `video/ui/components/ChapterListPanel.kt` | `Features/Detail/ChapterListPanelPolicy.swift` | 视频章节面板（章节条顶部/底部、展开收起、当前章节高亮、点击跳转与触感） |
| `video/ui/components/CircularGesturePercentMotionPolicy.kt` | `Features/Detail/CircularGesturePercentMotionPolicy.swift` | 圆形手势百分比变化速度决定动效时长与模糊半径，及输入速度跟踪 |
| `video/ui/components/CircularGesturePercentText.kt` | `Features/Detail/CircularGesturePercentTextPolicy.swift` | 圆形手势百分比钳制/文本格式/显示取整与缓动参数 |
| `video/ui/components/CoinDialog.kt` | `Features/Detail/CoinDialogPolicy.swift` | 投币数量合法性（1..剩余可投上限，不超过余额）、默认上限 2 与弹窗可见/内容键门控 |
| `video/ui/components/CoinTossDialog.kt` | `Features/Detail/CoinTossDialogPolicy.swift` | 投币对话框（1/2 枚选项、同时点赞勾选、余额与上限校验、确认载荷） |
| `video/ui/components/CoinTossMotion.kt` | `Features/Player/CoinTossMotion.swift` | 投币 400ms 动画帧：角色/箱体/硬币位移、透明度与两枚投币闪电帧 |
| `video/ui/components/CollectionAccessBadge.kt` | `Features/Detail/CollectionAccessBadgePolicy.swift` | 条目权限角标只按当前条目补全，失败保留已有标签，不给整个合集推断权限 |
| `video/ui/components/CollectionEpisodePolicy.kt` | `Features/Detail/CollectionEpisodePolicy.swift` | 合集当前集定位、懒列表索引、正序/倒序/最近观看排序与发布时间文案 |
| `video/ui/components/CollectionRow.kt` | `Features/Detail/CollectionRowPolicy.swift` | 视频合集展示行（合集名、当前集/总集数、播放中标记、沉浸式；按 bvid 或 cid 定位） |
| `video/ui/components/CollectionSheet.kt` | `Features/Detail/CollectionSheetPolicy.swift` | 合集选集面板（发布时间 yyyy-MM-dd HH:mm 与缺省集标题） |
| `video/ui/components/CollectionSubscriptionButton.kt` | `Features/Detail/CollectionSubscriptionButtonPolicy.swift` | 合集订阅按钮（已订阅/未订阅图标切换、登录门槛、操作中禁用、失败回滚与触感） |
| `video/ui/components/CommentAvatarPush.kt` | `Features/Detail/CommentAvatarPushPolicy.swift` | 评论头像上推（上推头像进入下一行顶部内边距、边界透明防遮挡、关闭时保留整行背景） |
| `video/ui/components/CommentCascadingContent.kt` | `Features/Detail/CommentCascadingContentPolicy.swift` | 评论层叠菜单转场（近临界阻尼展开 0.45s、收起更快 0.30s；焦点语义随切换清理） |
| `video/ui/components/CommentContentReveal.kt` | `Features/Detail/CommentContentRevealPolicy.swift` | 评论内联展开的初始可见性与 Miuix/MD3/减弱动效分支 |
| `video/ui/components/CommentDockVisibility.kt` | `Features/Detail/CommentDockVisibilityPolicy.swift` | 评论停靠栏显隐（按滚动方向上滑隐藏/下滑到顶显示、动效降级与隐藏时清语义） |
| `video/ui/components/CommentEmoteTextField.kt` | `Features/Detail/CommentEmoteTextFieldPolicy.swift` | 评论表情输入框（颜色回退、字号 16sp 回退、选区钳制与缓冲文本保留） |
| `video/ui/components/CommentFraudDialog.kt` | `Features/Detail/CommentFraudDialogPolicy.swift` | 评论反诈结果弹窗（按状态分级文案、删除评论/申诉入口、点击外部关闭与加载态） |
| `video/ui/components/CommentFraudFeedbackHost.kt` | `Features/Detail/CommentFraudFeedbackHostPolicy.swift` | 评论欺诈/可见性结果反馈宿主（enabled 才收集；仅 shadow banned 且有回调可删） |
| `video/ui/components/CommentInputDialog.kt` | `Features/Detail/CommentInputDialogPolicy.swift` | 评论输入弹层（7 尺寸常量、24 颜文字、页签优先级、四套尺寸策略与发送/提及 saver） |
| `video/ui/components/CommentMentionInsertPolicy.kt` | `Features/Comment/CommentMentionInsertPolicy.swift` | 识别光标前 @ 查询并替换/插入单个或多个 @提及 |
| `video/ui/components/CommentSearchSheet.kt` | `Features/Detail/CommentSearchSheetPolicy.swift` | 评论搜索抽屉（最热/最新、全部/只看UP主/充电评论三范围与条目过滤排序） |
| `video/ui/components/CommentSectionNotice.kt` | `Features/Detail/CommentSectionNoticePolicy.swift` | 评论主体服务端提示作为列表内容项（key/固定内容类型、16/12dp 内边距、次要文字色） |
| `video/ui/components/CommentSortFilterBar.kt` | `Features/Detail/CommentSortFilterBarPolicy.swift` | 评论排序/筛选栏（热门/最新、全部/UP/高能、搜索按钮与选中态） |
| `video/ui/components/CommentThreadDrag.kt` | `Features/Detail/CommentThreadDragPolicy.swift` | 楼中楼面板拖动关闭（位移/高度阈值、速度判定、静止回弹 0.5px、嵌套滚动交接） |
| `video/ui/components/CommentThreadNavigationBlur.kt` | `Features/Detail/CommentThreadNavigationBlurPolicy.swift` | 楼中楼导航返回只模糊被覆盖评论内容，深浅主题 scrim 上限 0.22/0.12 |
| `video/ui/components/CommentTranslationPolicy.kt` | `Features/Comment/CommentTranslationPolicy.swift` | 评论翻译入口语言构成判定（去 URL/@/表情/回复前缀，统计中/拉丁/非拉丁字符） |
| `video/ui/components/CommunityDanmakuPackDialog.kt` | `Features/Detail/CommunityDanmakuPackDialogPolicy.swift` | 社区弹幕包弹层（紧凑阈值 520dp、高度 clamp(屏高-24,260,620)、14/8 与 20/12 间距、标签上限 24、默认排序 USAGE、分页与加载更多、预览与导入规则上限） |
| `video/ui/components/CompatibleVideoSurface.kt` | `Features/Detail/CompatibleVideoSurfacePolicy.swift` | HDR 输出由画质与 colorTransfer 决定；翻转时按 HDR/普通输出选择 Surface 类型 |
| `video/ui/components/ControlCenterMotionSpec.kt` | `Features/Player/ControlCenterMotionSpec.swift` | 控制中心面板拖拽进度/关闭判定/释放速度钳制与液态玻璃弹簧规格 |
| `video/ui/components/DanmakuActionToolbar.kt` | `Features/Detail/DanmakuActionToolbarPolicy.swift` | 弹幕操作工具条（复制/举报/查看用户/屏蔽入口按条件显隐、横向滚动、弹窗锚点偏移） |
| `video/ui/components/DanmakuColorOptions.kt` | `Features/Detail/DanmakuColorOptionsPolicy.swift` | 弹幕颜色选择（12 色预设 + 自定义取色、#RRGGBB 文本、选中态与无障碍描述） |
| `video/ui/components/DanmakuComposerPolicy.kt` | `Features/Detail/DanmakuComposerPolicy.swift` | 弹幕发送颜色/选项/占位文案/输入栏与更多菜单展示判定 |
| `video/ui/components/DanmakuContextMenu.kt` | `Features/Detail/DanmakuContextMenuPolicy.swift` | 弹幕长按菜单（15 字撤回预览、屏蔽反馈、13 项举报原因码与 mm:ss/h:mm:ss 时间戳解析） |
| `video/ui/components/DanmakuPoolSheet.kt` | `Features/Detail/DanmakuPoolSheetPolicy.swift` | 弹幕池面板（12/8dp 行内边距、40dp 最小高、0.5dp 搜索边框与时间/热度排序筛选） |
| `video/ui/components/DanmakuReportForm.kt` | `Features/Detail/DanmakuReportPolicy.swift` | 弹幕举报原因合法性、原因 11 必填说明与提交内容裁剪 |
| `video/ui/components/DanmakuSameSendConfirmation.kt` | `Features/Detail/DanmakuSameSendConfirmationPolicy.swift` | 重复弹幕确认弹窗按钮可用性与文案 |
| `video/ui/components/DanmakuSendDialog.kt` | `Features/Detail/DanmakuSendDialogPolicy.swift` | 弹幕发送选择态（颜色回退白 16777215、模式 1、字号 25、VIP 渐变保留） |
| `video/ui/components/DanmakuSettingsPanel.kt` | `Features/Detail/DanmakuSettingsPanelSpecPolicy.swift` | 弹幕设置面板（锚点三态、17 色表面与深浅色 alpha 表、屏蔽规则三段分区/合并/计数/徽标 99+、页签带计数、横竖屏布局与最大宽高、背板拖拽关闭阈值、九种滑条参数与预览钳制） |
| `video/ui/components/DanmakuSettingsPanelAppearance.kt` | `Features/Detail/DanmakuSettingsPanelAppearancePolicy.swift` | 弹幕设置面板表面/文字/强调色 token 解析 |
| `video/ui/components/DanmakuSettingsPanelBody.kt` | `Features/Detail/DanmakuSettingsPanelBodyPolicy.swift` | 弹幕设置面板正文（固定标题与完成操作、仅内容滚动、玻璃与原生共用几何） |
| `video/ui/components/DanmakuSettingsPanelFrame.kt` | `Features/Detail/DanmakuSettingsPanelFramePolicy.swift` | 视频/直播共用弹幕面板外壳（12dp 圆角 + 玻璃圆角、低模糊预算强制降级） |
| `video/ui/components/DanmakuSettingsPanelHost.kt` | `Features/Detail/DanmakuSettingsPanelHostPolicy.swift` | 弹幕设置弹窗宿主（玻璃/原生分支、背后模糊、降动效退出直接 snap、返回关闭与窗格语义） |
| `video/ui/components/DanmakuSettingsSlider.kt` | `Features/Detail/DanmakuSettingsSliderPolicy.swift` | 弹幕参数滑杆（标题/当前值/恢复同排；拖动预览与松手保存独立；可选销毁时提交） |
| `video/ui/components/DanmakuToolbarBubbleShape.kt` | `Features/Detail/DanmakuToolbarBubbleShapePolicy.swift` | 弹幕工具气泡箭头方向/圆角/半底宽与 X 坐标钳制 |
| `video/ui/components/EmotePanelSheet.kt` | `Features/Detail/EmotePanelSheetPolicy.swift` | 表情面板底部 Sheet（按包切换、自适应列数、插入草稿、加载错误重试、选择后保持展开） |
| `video/ui/components/EpisodeListNavigationActions.kt` | `Features/Detail/EpisodeListNavigationPolicy.swift` | 合集/分P 回顶回底预跳索引、边界回弹参数与按钮可用性 |
| `video/ui/components/EpisodeSelectionSheet.kt` | `Features/Detail/EpisodeSelectionSheetPolicy.swift` | 选集面板（剧集列表、当前集高亮、倒序开关、展开状态与选后关闭） |
| `video/ui/components/EpisodeSheetLayoutPolicy.kt` | `Features/Detail/EpisodeSheetLayoutPolicy.swift` | 选集弹层按横竖屏 0.85/0.6 比例与 480/560 上限计算高度 |
| `video/ui/components/EpisodeSortTransition.kt` | `Features/Detail/EpisodeSortTransition.swift` | 分P/合集排序切换时的位移方向（倒序 -1，其余 1） |
| `video/ui/components/FavoriteFolderMenuSource.kt` | `Features/Detail/FavoriteFolderMenuSourcePolicy.swift` | 收藏夹菜单来源锚点（播放器/详情两个来源随页面保留，仅记录实际触碰入口） |
| `video/ui/components/FavoriteFolderSheet.kt` | `Features/Detail/FavoriteFolderSheetPolicy.swift` | 收藏夹选择弹窗（文件夹列表、当前选中、新建入口、保存确认与私密标志） |
| `video/ui/components/GlassComponents.kt` | `Features/Detail/GlassComponentsPolicy.swift` | 玻璃封面时长标签与首页阴影文字样式一致，不使用黑底胶囊 |
| `video/ui/components/InputOverlayLayoutPolicy.kt` | `Features/Detail/InputOverlayLayoutPolicy.swift` | 宽窗口底部输入弹层最大宽度 640dp |
| `video/ui/components/InputPanelMotion.kt` | `Features/Detail/InputPanelMotionPolicy.swift` | 输入面板动效状态（可见度 * (1-返回进度)、挂载/打开状态与关闭回调） |
| `video/ui/components/InteractiveChoiceOverlay.kt` | `Features/Detail/InteractiveChoiceOverlayPolicy.swift` | 互动选择浮层（选项列表、选中提交 edgeId/cid、倒计时关闭与折叠为结果态） |
| `video/ui/components/LandscapeDanmakuComposer.kt` | `Features/Detail/LandscapeDanmakuComposerPolicy.swift` | 横屏弹幕发送器（0x0B0B0B/0xF4F5F7 颜色、发送中禁用与 VIP 渐变颜色降级） |
| `video/ui/components/LandscapeSidePanel.kt` | `Features/Detail/LandscapeSidePanelPolicy.swift` | 横屏侧边面板（面板宽度、展开/收起偏移、拖动进度、松手吸附与内容裁切） |
| `video/ui/components/ModalChildScroll.kt` | `Features/Detail/ModalChildScrollPolicy.swift` | 弹窗子列表先消费手势，仅截断到达边界后的剩余位移，避免详情页跟随滚动 |
| `video/ui/components/NagramChatAvatarPlacement.kt` | `Features/Detail/NagramChatAvatarPlacement.swift` | 评论头像受视口底部/分组顶部/单元格底部约束的垂直定位 |
| `video/ui/components/NativeDanmakuToggleButton.kt` | `Features/Detail/NativeDanmakuToggleButtonPolicy.swift` | 弹幕开关按钮状态（E803/E802 字形、开关态描述、激活/未激活着色、默认 22dp） |
| `video/ui/components/PagesSelector.kt` | `Features/Detail/PagesSelectorPolicy.swift` | 分 P 选择器（分页列表、当前 P 高亮、倒序、滚动到当前项与触感） |
| `video/ui/components/PiliDanmakuReportActions.kt` | `Features/Detail/PiliDanmakuReportActionsPolicy.swift` | 弹幕举报提交（ID 非法直接提示；说明文本去空白；成功后按需屏蔽用户；取消透传） |
| `video/ui/components/PiliPlusDanmakuSendIcon.kt` | `Features/Detail/PiliPlusDanmakuSendIconPolicy.swift` | PiliPlus 弹幕发送图标（电视 + 弹幕与发送箭头组合，固定内容描述与尺寸） |
| `video/ui/components/PlainLandscapeDanmakuComposer.kt` | `Features/Detail/PlainLandscapeDanmakuComposerPolicy.swift` | 横屏弹幕普通发送弹窗（初始颜色/模式/字号/文本/高能命令；发送中禁用；安全区与 IME） |
| `video/ui/components/PlaybackCdnDiagnostics.kt` | `Features/Detail/PlaybackCdnDiagnosticsPolicy.swift` | 播放 CDN 诊断（插件启用才显示；刷新防重入；失败保留上次结果；取消透传） |
| `video/ui/components/PlaybackHttp3Notice.kt` | `Features/Detail/PlaybackHttp3NoticePolicy.swift` | HTTP/3 首次提示的焦点门控、700ms 延迟与 1800ms 展示时长 |
| `video/ui/components/PlayerAspectRatioSession.kt` | `Features/Detail/PlayerAspectRatioSession.swift` | 按 owner/内容 key 复用临时宽高比会话，每 owner 最多 16 条 |
| `video/ui/components/PlayerAudioBluetoothDialog.kt` | `Features/Detail/PlayerAudioBluetoothDialogPolicy.swift` | 播放器音频与蓝牙弹窗（音量 1..3 增益百分比、AV 同步 10ms 吸附、单声道等开关） |
| `video/ui/components/PlayerDetailPanelMotion.kt` | `Features/Detail/PlayerDetailPanelMotionPolicy.swift` | 详情面板拖拽与返回手势（进度映射、预测性返回兼容、键盘返回拦截、动效开关） |
| `video/ui/components/PlayerEpisodeMenu.kt` | `Features/Video/PlayerEpisodeMenuSpecPolicy.swift` | 播放器选集菜单（三放置策略 ANCHOR_END/END_BOTTOM/CENTER、两个来源项与 w9v_part_list、页签角色 SECONDARY、反向排序与选中态语义、Popup 定位与关闭行为） |
| `video/ui/components/PlayerEpisodeMenuPolicy.kt` | `Features/Video/PlayerEpisodeMenuPolicy.swift` | 详情/音频/播放器选集菜单投影、分组、元数据文案与浮窗定位 |
| `video/ui/components/PlayerFeedbackGlass.kt` | `Features/Detail/PlayerFeedbackGlassPolicy.swift` | 播放手势反馈玻璃胶囊（液态玻璃 + 组件动效 + 未降动效才滚动数字；固定无障碍描述） |
| `video/ui/components/PlayerMenuEditor.kt` | `Features/Detail/PlayerMenuEditorPolicy.swift` | 播放器自定义菜单（三种放置文案、顺序合并去重、可见性判定与退出拦截） |
| `video/ui/components/PlayerMenuValues.kt` | `Features/Player/PlayerMenuValues.swift` | 播放器菜单开关文案与定时分钟/未设置格式化 |
| `video/ui/components/PlayerNativeSettings.kt` | `Features/Detail/PlayerNativeSettingsPolicy.swift` | 播放器原生设置弹窗主题（顶部快捷位标题、原生控件关玻璃、弹窗玻璃跟随开关） |
| `video/ui/components/PlayerOptionStyle.kt` | `Features/Detail/PlayerOptionStylePolicy.swift` | 播放器选项自绘仅 Miuix 非玻璃路径收口；MD3 与玻璃沿用原样式 |
| `video/ui/components/PlayerPanelPopupBackHandler.kt` | `Features/Detail/PlayerPanelPopupBackHandlerPolicy.swift` | 播放器与其他独立弹窗共用当前窗口的返回手势回调注册与清理 |
| `video/ui/components/PlayerPanelViewport.kt` | `Features/Detail/PlayerPanelViewport.swift` | 横屏侧面板可见末端内缩量、多面板最小左边界与占用登记表 |
| `video/ui/components/PlayerPipEntryAction.kt` | `Features/Player/PlayerPipEntryAction.swift` | 按迷你播放器模式/系统 PiP 支持/后台播放选择系统 PiP 或应用内迷你窗 |
| `video/ui/components/PlayerPopupGeometry.kt` | `Features/Player/PlayerPopupGeometry.swift` | 弹窗锚点收回安全区、视口高度与按布局方向/锚点计算偏移 |
| `video/ui/components/PlayerPopupHostState.kt` | `Features/Player/PlayerPopupHostPolicy.swift` | 宿主退场/脱离窗口/非活跃时停止创建原生弹窗 |
| `video/ui/components/PlayerSelectionPopup.kt` | `Features/Detail/PlayerSelectionPopupPolicy.swift` | 播放器选项弹窗（5 种定位、440/120/288dp 尺寸约束与玻璃宿主判定） |
| `video/ui/components/PlayerSettingsMenuLayoutPolicy.kt` | `Features/Player/PlayerSettingsMenuLayoutPolicy.swift` | 按横竖屏计算设置菜单最大宽高 |
| `video/ui/components/PlayerSleepTimerPolicy.kt` | `Features/Player/PlayerSleepTimerPolicy.swift` | 睡眠定时预设分钟去重排序 |
| `video/ui/components/PlayerSleepTimerSettings.kt` | `Features/Detail/PlayerSleepTimerSettingsPolicy.swift` | 播放器睡眠定时设置（预设档位、播放完当前视频停、深夜建议、关闭定时） |
| `video/ui/components/PlayerSubtitleSettingsPanel.kt` | `Features/Detail/PlayerSubtitleSettingsPanelPolicy.swift` | 字幕设置面板（显示模式、字号缩放、颜色、描边、背景透明度、底部偏移与恢复默认） |
| `video/ui/components/PlayerUpNextAndDrawerOverlays.kt` | `Features/Detail/PlayerUpNextAndDrawerOverlaysPolicy.swift` | 播完推荐（8s 倒计时窗口、30s 最小时长、队列优先与门控）与全屏抽屉初始页签 |
| `video/ui/components/PortraitVideoEnhancementSurface.kt` | `Features/Detail/PortraitVideoEnhancementSurfacePolicy.swift` | 竖屏视频增强输出会话（预期媒体 ID、首帧确认、GL 管线与原生截图门控） |
| `video/ui/components/QualityMenu.kt` | `Features/Detail/QualityMenuPolicy.swift` | 清晰度选择菜单（是否可切换、登录/VIP 解锁提示、选中项、居中弹出与关闭） |
| `video/ui/components/QualitySelectionPolicy.kt` | `Features/Player/QualitySelectionPolicy.swift` | 清晰度不可用原因（大会员/登录/不可切换） |
| `video/ui/components/RelatedVideoActionPolicy.kt` | `Features/Detail/RelatedVideoActionPolicy.swift` | 相关推荐反馈原因、隐藏 BVID 过滤与标题关键词提取 |
| `video/ui/components/RelatedVideoActionSheet.kt` | `Features/Detail/RelatedVideoActionSheetPolicy.swift` | 相关推荐操作弹层（0.85 屏高玻璃上限、bvid 才接 BPX 与入队项、下一首/加入队列提示成对、分隔线 0.45、玻璃延迟分发） |
| `video/ui/components/RelatedVideoCardLayoutPolicy.kt` | `Features/Detail/RelatedVideoCardLayoutPolicy.swift` | 相关视频卡片宽度阈值 320 决定横向/堆叠布局 |
| `video/ui/components/RelatedVideoItem.kt` | `Features/Detail/RelatedVideoItemPolicy.swift` | 相关推荐卡片（单列/骨架 3 行、无按压缩放与触感、来源路由去查询与 video/ 前缀宿主路由） |
| `video/ui/components/RelatedVideoList.kt` | `Features/Detail/RelatedVideoListLayoutPolicy.swift` | 相关推荐列表按真实窗格宽度统一计算卡片布局（内容/行 padding 分别像素取整） |
| `video/ui/components/ReplyCommentImageSaver.kt` | `Features/Comment/ReplyCommentImageSaver.swift` | 评论分享图片作者/正文/精确时间与点赞/二维码地址/生成时间规格 |
| `video/ui/components/ReplyComponents.kt` | `Features/Detail/ReplyComponentsPolicy.swift` | 回复组件（5 链接前缀解析、5 条正则、5 徽章 id、4 标签前缀、3 预览上限与 512 标题缓存阈值） |
| `video/ui/components/ReplyMenuContract.kt` | `Features/Detail/ReplyMenuContract.swift` | 评论更多菜单绑定解析（举报/仅本人查欺诈/UP与作者可置顶） |
| `video/ui/components/ReplyPreviewState.kt` | `Features/Detail/ReplyPreviewCache.swift` | 楼中楼预览补拉缓存（账号/主体隔离、60 秒新鲜度、128 条上限） |
| `video/ui/components/ReplyRichTextGestures.kt` | `Features/Detail/ReplyRichTextGesturesPolicy.swift` | 评论富文本点击（剥离 LinkAnnotation 避免触控扩展区吞点击，保留基础样式；链接命中按范围判定） |
| `video/ui/components/ReportReasonDialog.kt` | `Features/Detail/ReportReasonPolicy.swift` | 举报原因代码与文案列表 |
| `video/ui/components/SeekPreviewBubble.kt` | `Features/Detail/SeekPreviewBubblePolicy.swift` | 进度预览气泡（9:16 比例、140dp 边距、<72dp 隐藏、偏移钳制与等比目标矩形） |
| `video/ui/components/SeekPreviewFilmstrip.kt` | `Features/Detail/SeekPreviewFilmstripPolicy.swift` | 精准拖动胶片带（雪碧图缓存 6 张、4 个主题色与 // 补 https:） |
| `video/ui/components/SkeletonComponents.kt` | `Features/Detail/SkeletonComponentsPolicy.swift` | 骨架组件（头像圆/文本行/卡片块规格、扫光、深色自适应与清语义） |
| `video/ui/components/SleepTimerWindDownComponents.kt` | `Features/Detail/SleepTimerWindDownComponentsPolicy.swift` | 睡眠定时渐弱组件（剩余倒计时、渐弱阶段、提前提示、自定义分钟校验与取消） |
| `video/ui/components/SpeedSelectionPanel.kt` | `Features/Detail/SpeedSelectionPanel.swift` | 播放倍速按钮文案格式化（1.0 显示倍速/正常，其余显示倍速值） |
| `video/ui/components/SponsorSkipUI.kt` | `Features/Detail/SponsorSkipUIPolicy.swift` | 空降跳过 UI（SKIP/MUTE/FULL/POI 动作标签与撤销条/静音条可见性） |
| `video/ui/components/SubReplyDetailComponents.kt` | `Features/Detail/SubReplyDetailComponentsPolicy.swift` | 楼中楼详情（语义标签、8/0/0/6dp 布局、滚动恢复四动作、加载更多与对话入口条件） |
| `video/ui/components/SubReplySheet.kt` | `Features/Detail/SubReplySheetPolicy.swift` | 楼中楼面板（安全区绘制内边距、最大高度 85%、返回手势处理、材质样式与裁切） |
| `video/ui/components/SubReplyThreadRowContent.kt` | `Features/Detail/SubReplyThreadRowContentPolicy.swift` | 楼中楼行内容（1.5dp 连线、缩进肘部、折叠/展开发回复箭头、子孙数文案） |
| `video/ui/components/SubReplyThreadRows.kt` | `Features/Detail/SubReplyThreadRowsPolicy.swift` | 楼中楼线程缩进与连线（宽度 ≥840/680/520 对应 5/4/3 层；最大深度 30；回复前缀识别） |
| `video/ui/components/TwoFingerSpeedFeedbackOverlay.kt` | `Features/Detail/TwoFingerSpeedFeedbackOverlayPolicy.swift` | 双指倍速手势反馈浮层（目标倍速标签、快进/快退方向、缩放淡入淡出、玻璃圆角与最大宽度） |
| `video/ui/components/UpPreviewSheet.kt` | `Features/Detail/UpPreviewSheetSpecPolicy.swift` | UP 预览弹层（关注二次确认、预测性返回、嵌套滚动表头折叠、网格键 index:bvid、标题 2 行、三态分支、底部安全区与 sheet 动效） |
| `video/ui/components/UpPreviewSheetPolicy.kt` | `Features/Detail/UpPreviewSheetPolicy.swift` | UP 半屏表面色/统计文本/视频点击/拖动关闭/可见进度与联合扩张 |
| `video/ui/components/VideoActionFeedbackHost.kt` | `Features/Detail/VideoActionFeedbackHostPolicy.swift` | 操作反馈宿主（3 锚点对齐、强调/普通两套尺寸与底透明度、0.92/0.96 缩放与 0.98 文字 alpha） |
| `video/ui/components/VideoActionSuccessHaptic.kt` | `Features/Detail/VideoActionSuccessHapticPolicy.swift` | 成功事件即时触感确认；页面隐藏/后台/失焦时丢弃，不在恢复后补振 |
| `video/ui/components/VideoAspectRatio.kt` | `Features/Detail/VideoAspectRatioViewportPolicy.swift` | 播放器视口比例（半屏一律 FIT、宽高/原始/限制特殊布局、16:9/4:3 信箱与 SDK34 SurfaceView 同步修复） |
| `video/ui/components/VideoAspectRatioPreferenceMapper.kt` | `Features/Detail/VideoAspectRatioPreferenceMapper.swift` | 全屏宽高比偏好与播放器宽高比 9 种枚举互转 |
| `video/ui/components/VideoCardSkeleton.kt` | `Features/Detail/VideoCardSkeletonPolicy.swift` | BGM 推荐骨架复用首页骨架剪影；动效门控忽略组件动效开关、关闭壁纸取色并启用省流态 |
| `video/ui/components/VideoCommentAppearance.kt` | `Features/Detail/VideoCommentAppearancePolicy.swift` | 评论区配色派生、文字角色字号解析与阅读倍率 |
| `video/ui/components/VideoCommentBackToTopPolicy.kt` | `Features/Comment/VideoCommentBackToTopPolicy.swift` | 视频评论区回到顶部按钮阈值 |
| `video/ui/components/VideoCommentFloatingHeader.kt` | `Features/Detail/VideoCommentFloatingHeaderPolicy.swift` | 普通视频与番剧共用评论操作栏（标题随滚动折叠、排序控件不跟随） |
| `video/ui/components/VideoCommentLoadError.kt` | `Features/Detail/VideoCommentLoadErrorPolicy.swift` | 评论区加载错误居中排版规范（左右 24dp/上下 16dp/间距 12dp、错误色标题 + 重试按钮） |
| `video/ui/components/VideoCommentSheetHost.kt` | `Features/Detail/VideoCommentSheetHostPolicy.swift` | 评论区宿主（0.60 高度/0.5 遮罩、预测返回三级目标、拖动 0.98 关闭与进度合成） |
| `video/ui/components/VideoCommentSkeletonSlots.kt` | `Features/Detail/VideoCommentSkeletonSlotsPolicy.swift` | 评论骨架独立槽位常量、动画参数与最小槽位数 |
| `video/ui/components/VideoCommentVoteCard.kt` | `Features/Detail/VideoCommentVoteCardPolicy.swift` | 评论投票卡（选项百分比取整、总票数、我的已投选项、截止状态与投票弹窗入口） |
| `video/ui/components/VideoControlCenterMotion.kt` | `Features/Detail/VideoControlCenterMotionPolicy.swift` | 视频控制中心面板拖拽动效（位移映射进度、松手收起、变换原点、高度约束与动效开关） |
| `video/ui/components/VideoPlayerMenuEntries.kt` | `Features/Detail/VideoPlayerMenuEntriesPolicy.swift` | 全屏更多菜单条目（附近接力/稍后再看/笔记/缓存/封面/定时/A-B/播放地址/章节按状态显隐） |
| `video/ui/components/VideoScreenshotSharePrompt.kt` | `Features/Detail/VideoScreenshotSharePolicy.swift` | 截图进行中/待分享门控与保存后的回调/分享弹窗路由 |
| `video/ui/components/VideoSettingsPanel.kt` | `Features/Detail/VideoSettingsPanelPolicy.swift` | 播放器设置面板（编解码标签与 MIUIX/色调/默认三套视觉规格） |
| `video/ui/components/VideoSettingsPanelActionPolicy.kt` | `Features/Player/VideoSettingsPanelActionPolicy.swift` | 按宽度档位返回设置面板按钮高度/最小宽度/内边距/图标尺寸 |
| `video/ui/feedback/LikeBurstAnchor.kt` | `Features/Detail/LikeBurstAnchorPolicy.swift` | 按钮锚点槽位（代际号防竞态清除、3500ms 延迟）与动作锚点登记表 |
| `video/ui/feedback/TripleActionMotionSpec.kt` | `Features/Detail/TripleActionMotionSpec.swift` | 三连庆祝动效时长规格与减少动态效果模式 |
| `video/ui/feedback/TripleActionVisualStatePolicy.kt` | `Features/Detail/TripleActionVisualStatePolicy.swift` | 三连本地点赞/投币数/收藏状态与已投满/最多投失败视为已投 |
| `video/ui/feedback/TriplePressHapticPolicy.kt` | `Features/Detail/TriplePressHapticPolicy.swift` | 三连蓄力进度节点、单调触感节奏追踪、强度倍率与富触感回调分发 |
| `video/ui/feedback/VideoActionCountText.kt` | `Features/Detail/VideoActionCountText.swift` | 本地显式点赞/投币/收藏请求计数与计数动画门控 |
| `video/ui/feedback/VideoActionFeedbackMessagePolicy.kt` | `Features/Detail/VideoActionFeedbackMessagePolicy.swift` | 三连全部成功/部分成功/失败文案 |
| `video/ui/feedback/VideoActionFeedbackPolicy.kt` | `Features/Detail/VideoActionFeedbackPolicy.swift` | 视频反馈锚点/位置、关注与三连提交可用条件 |
| `video/ui/feedback/VideoTriplePressState.kt` | `Features/Detail/VideoTriplePressState.swift` | 长按三连蓄力进度与按压状态机 |
| `video/ui/gesture/GestureLevelOverlay.kt` | `Features/Detail/GestureLevelOverlaySpecPolicy.swift` | 手势等级浮层（900ms 自动隐藏、亮度/音量/全屏类型推断、百分比取整、方向图标与全屏图标、安全区并集、缩放淡入淡出与触摸穿透、圆弧角度） |
| `video/ui/gesture/GestureLevelOverlayPolicy.kt` | `Features/Detail/GestureLevelOverlayPolicy.swift` | 亮度/音量手势反馈三种皮肤、布局对齐、颜色规格与图标档位 |
| `video/ui/gesture/GlassGestureLevelHapticPolicy.kt` | `Features/Detail/GlassGestureLevelHapticPolicy.swift` | 液态玻璃手势 21 格/4 格大刻度触感、44/64ms 间隔与边界锁存 |
| `video/ui/gesture/Md3GestureLevelHapticPolicy.kt` | `Features/Detail/Md3GestureLevelHapticPolicy.swift` | 手势百分比 5% 档位与 0/100 边界触感、70ms 冷却与边界锁存 |
| `video/ui/gesture/PlayerGestureHandler.kt` | `Features/Detail/PlayerGestureHandlerPolicy.swift` | 播放器手势（左/右 30% 亮度音量、纵向 0..1 钳制、进度预览与 20px 提交阈值） |
| `video/ui/gesture/TwoFingerSpeedGesturePolicy.kt` | `Features/Detail/TwoFingerSpeedGesturePolicy.swift` | 双指速度手势开关互斥、轴向锁定与按拖距计算倍速档位 |
| `video/ui/overlay/AdvancedDanmakuOverlay.kt` | `Features/Detail/AdvancedDanmakuOverlayPolicy.swift` | 高级弹幕覆盖层（仅成员/数量变化重组，位移读媒体时间；热预算降级并发上限） |
| `video/ui/overlay/AspectRatioPanel.kt` | `Features/Detail/AspectRatioPanelPolicy.swift` | 画面比例选择面板（左侧滑入、比例选项选中、纵向拖动收起、背景遮罩） |
| `video/ui/overlay/BasDanmakuOverlay.kt` | `Features/Detail/BasDanmakuOverlayPolicy.swift` | BAS 高级弹幕覆盖层（按播放时间取目标、点击命中跳转链接、热预算降级与指针容差） |
| `video/ui/overlay/BasScenePainter.kt` | `Features/Detail/BasScenePainterPolicy.swift` | BAS 场景绘制器（时间轴状态、按层级排序绘制、透视投影、缩放字重透明度与命中测试） |
| `video/ui/overlay/BiliTvBufferingIndicator.kt` | `Features/Detail/BiliTvBufferingIndicatorPolicy.swift` | 缓冲指示器（缓冲中显示动画与网速文本、B/s 到 MB/s 格式化、播放即隐藏） |
| `video/ui/overlay/BottomControlBar.kt` | `Features/Detail/BottomControlBarPolicy.swift` | 底部控制条（时长回退、预览/过渡位置钳制、触摸映射进度、字幕轨过滤去重与共享外层宿主） |
| `video/ui/overlay/BottomRightControls.kt` | `Features/Player/BottomRightControlsSpecPolicy.swift` | 横屏右下控制组（倍速/画质/比例三按钮、菜单互斥与画质收起、TopStart/TopEnd 对齐与居中倍速菜单） |
| `video/ui/overlay/BottomRightControlsLayoutPolicy.kt` | `Features/Player/BottomRightControlsLayoutPolicy.swift` | 右下角控制区按 4 档宽度返回间距/偏移/圆角/字号/内边距 |
| `video/ui/overlay/CenterPlaybackControl.kt` | `Features/Detail/CenterPlaybackControlPolicy.swift` | 播放器中央播放/暂停控制（播放中显示暂停、暂停显示播放；圆形表面与淡入淡出） |
| `video/ui/overlay/CommandDanmakuOverlay.kt` | `Features/Detail/CommandDanmakuOverlayHostPolicy.swift` | 指令弹幕覆盖层（五类卡片显隐、显示窗口与滑动过期、投票比例与选中高亮、5 星档位 2/4/6/8/10 阈值、位置比例钳制与最大宽 280dp、触摸消费） |
| `video/ui/overlay/CommandDanmakuOverlayState.kt` | `Features/Detail/CommandDanmakuOverlayState.swift` | 互动弹幕投票/评分会话状态（已关闭、选择、提交中与评分汇总） |
| `video/ui/overlay/FineScrubbingGuide.kt` | `Features/Detail/FineScrubbingGuide.swift` | 精细拖动首次引导进程内只展示一次（不持久化用户偏好） |
| `video/ui/overlay/FullscreenDoubleTapPolicy.kt` | `Features/Detail/FullscreenDoubleTapPolicy.swift` | 全屏双击左右快退/快进/暂停动作与递增代次秒数提示事件 |
| `video/ui/overlay/FullscreenKeyboardPolicy.kt` | `Features/Player/FullscreenKeyboardPolicy.swift` | 全屏键盘按键到播放/快进快退/全屏/静音/弹幕/锁定动作映射 |
| `video/ui/overlay/FullscreenPlayerOverlay.kt` | `Features/Detail/FullscreenPlayerOverlayPolicy.swift` | 全屏覆盖层（96/90dp 手势排除、0.12 退出阈值、快捷键映射、拖动门控与 450ms 旋转等待） |
| `video/ui/overlay/FullscreenPlayerOverlayPollingPolicy.kt` | `Features/Player/FullscreenPlayerOverlayPollingPolicy.swift` | 全屏控制栏自动隐藏条件 |
| `video/ui/overlay/HotDanmakuBar.kt` | `Features/Detail/HotDanmakuBarPolicy.swift` | 高能弹幕条（热门弹幕列表、当前项循环、收藏点赞切换、最大宽度与单行省略） |
| `video/ui/overlay/ImmersiveStatusBarBackdrop.kt` | `Features/Detail/ImmersiveStatusBarBackdropPolicy.swift` | 沉浸式状态栏背景（帧模糊、高度裁切、低版本降级、无帧回退纯色与滚动冻结） |
| `video/ui/overlay/InlineVideoStatusBarBackdrop.kt` | `Features/Detail/InlineVideoStatusBarBackdropPolicy.swift` | 内联视频状态栏背景（SDK 31 模糊门槛、遮罩透明度、模糊幅度、裁切与颜色滤镜降级） |
| `video/ui/overlay/InlineVideoStatusBarIcons.kt` | `Features/Detail/InlineVideoStatusBarIconsPolicy.swift` | 内联视频状态栏图标明暗（0.34 遮罩透明度；环境帧/封面条带亮度判定；180ms 防抖） |
| `video/ui/overlay/LandscapeDanmakuInput.kt` | `Features/Detail/LandscapeDanmakuInputPolicy.swift` | 横屏弹幕输入框（卡片容器裁切、白色 15% 底、最小高度 48dp、占位文案） |
| `video/ui/overlay/LandscapeEndDrawerLayoutPolicy.kt` | `Features/Detail/LandscapeEndDrawerLayoutPolicy.swift` | 横屏结束抽屉按窗口宽度尺寸规格与预留宽度 |
| `video/ui/overlay/LandscapeUpInfo.kt` | `Features/Detail/LandscapeUpInfoPolicy.swift` | 横屏左上角 UP 主信息（圆形头像 + 单行省略昵称、卡片容器承载） |
| `video/ui/overlay/LiveDanmakuOverlay.kt` | `Features/Live/LiveDanmakuOverlayPolicy.swift` | 直播弹幕覆盖层（100ms 批处理、表情正则 \[(.*?)\]、20s 历史窗、160/80/48 容量阈值、显示区域钳制、按 sessionKey+Surface 重建与被动覆盖） |
| `video/ui/overlay/LiveDanmakuRenderPolicy.kt` | `Features/Detail/LiveDanmakuRenderPolicy.swift` | 直播弹幕多窗口/渲染工作门控与显示区域安全钳制 |
| `video/ui/overlay/MiniPlayerOverlay.kt` | `Features/Detail/MiniPlayerOverlayPolicy.swift` | 小窗播放器（160x90 与 16:9、缩放 0.7..1.4、左右边缘吸附与纵向边界、惯性目标、拖拽暂停、铰链约束、上下集边界、PiP 门控与位置保存键） |
| `video/ui/overlay/MiniPlayerOverlayChromePolicy.kt` | `Features/Player/MiniPlayerOverlayChromePolicy.swift` | 迷你播放器控制层显示/进度条透明度与按宽高布局按钮 |
| `video/ui/overlay/MiniPlayerOverlayLayoutPolicy.kt` | `Features/Detail/MiniPlayerOverlayLayoutPolicy.swift` | 迷你播放器按窗口宽度尺寸规格与自适应宽高比尺寸 |
| `video/ui/overlay/MiniPlayerOverlayPollingPolicy.kt` | `Features/Player/MiniPlayerOverlayPollingPolicy.swift` | 迷你播放器进度轮询条件与播放/暂停间隔 |
| `video/ui/overlay/MiniPlayerOverlayPositionPolicy.kt` | `Features/Detail/MiniPlayerOverlayPositionPolicy.swift` | 迷你播放器边界钳制、铰链安全区、尺寸变更、甩动藏边与松手落点 |
| `video/ui/overlay/MiniPlayerOverlayShellPolicy.kt` | `Features/Player/MiniPlayerOverlayShellPolicy.swift` | 悬浮迷你播放器外壳圆角/阴影/主题色适配 |
| `video/ui/overlay/NativePlayerSideControls.kt` | `Features/Detail/NativePlayerSideControlsPolicy.swift` | MD3/Miuix 非玻璃播放器侧边按钮（34dp、圆角 8dp/图标 20dp、半透明黑底） |
| `video/ui/overlay/NextWatchOverlay.kt` | `Features/Detail/NextWatchOverlayPolicy.swift` | 下一集续播浮层（播放结束显示、倒计时自动播、关闭与生命周期前台判定） |
| `video/ui/overlay/PersistentProgressBar.kt` | `Features/Detail/PersistentProgressBarPolicy.swift` | 常驻底部进度条进度比例（时长无效归零、钳制 0...1） |
| `video/ui/overlay/PiliCdnService.kt` | `Features/Detail/PiliCdnServicePolicy.swift` | CDN 线路选择统一委托给播放 CDN 偏好，不维护第二套枚举与重写逻辑 |
| `video/ui/overlay/PiliCollectionMenuSession.kt` | `Features/Detail/PiliCollectionMenuSessionPolicy.swift` | Pili 合集菜单会话（订阅状态可空、加载订阅、倒序切换、当前集 aid、订阅 ID） |
| `video/ui/overlay/PiliEpisodeNavigation.kt` | `Features/Detail/PiliEpisodeNavigation.swift` | 分P/外部队列/合集/相关推荐上一集下一集遍历（反向、循环、自动连播） |
| `video/ui/overlay/PiliHeaderTriplePressState.kt` | `Features/Detail/PiliHeaderTriplePressPolicy.swift` | 顶栏长按三连 200ms 延迟、1200ms 蓄力、400ms 回退与点赞判定 |
| `video/ui/overlay/PiliPlaybackInformationDialog.kt` | `Features/Detail/PiliPlaybackInformationDialogPolicy.swift` | 播放信息弹窗（清晰度/编码/分辨率/码率/CDN/丢帧条目、复制全部、刷新与关闭） |
| `video/ui/overlay/PiliPlayerMenuPolicy.kt` | `Features/Player/PiliPlayerMenuPolicy.swift` | 编码族偏好选项、音量放大 1–3 归一化与毫贝转换、可编辑 URL 与播放身份匹配 |
| `video/ui/overlay/PiliPlayerMenuSession.kt` | `Features/Detail/PiliPlayerMenuSessionPolicy.swift` | Pili 播放菜单会话（首清晰度编码去重、H264/H265/AV1/DV 回退与音效回调身份校验） |
| `video/ui/overlay/PiliPlayerSleepTimer.kt` | `Features/Detail/PiliPlayerSleepTimerPolicy.swift` | 定时睡眠状态机、播完当前视频结束条件与自动换集/错误结束 |
| `video/ui/overlay/PiliSponsorMenuSession.kt` | `Features/Detail/PiliSponsorMenuSessionPolicy.swift` | Pili SponsorBlock 菜单会话（片段行为、数据源模式、跳过按钮显隐、进度标记提交与错误提示） |
| `video/ui/overlay/PlaybackButtonComponents.kt` | `Features/Detail/PlaybackButtonComponentsPolicy.swift` | 播放/暂停覆盖按钮图标、无障碍描述与白色着色 |
| `video/ui/overlay/PlaybackOrderDisplayPolicy.kt` | `Features/Player/PlaybackOrderDisplayPolicy.swift` | 播放完成行为紧凑/完整标签 |
| `video/ui/overlay/PlaybackOrderSelectionSheet.kt` | `Features/Player/PlaybackOrderSelectionDefaultsPolicy.swift` | 播放顺序弹层（全屏 END/居中、无标题、当前项禁用、LIGHT 触感与选择后收起） |
| `video/ui/overlay/PlaybackOrderSelectionSheetPolicy.kt` | `Features/Player/PlaybackOrderSelectionSheetPolicy.swift` | 播放完成行为选项顺序 |
| `video/ui/overlay/PlayerActionCountBadge.kt` | `Features/Detail/PlayerActionCountBadgePolicy.swift` | 播放器操作计数角标（溢出钳制、设置开关显隐、等宽数字与阴影文字） |
| `video/ui/overlay/PlayerChromeLayout.kt` | `Features/Player/PlayerChromeLayout.swift` | 全屏播放器边缘/圆形按钮/进度行/按钮间距等尺寸常量 |
| `video/ui/overlay/PlayerControlGlass.kt` | `Features/Detail/PlayerControlGlassPolicy.swift` | 播放器控制玻璃（胶囊尺寸/圆角、拖动位移、动效与降动效、低模糊预算降级与透明度） |
| `video/ui/overlay/PlayerControlRows.kt` | `Features/Detail/PlayerControlRowsPolicy.swift` | 播放器控制行（主/次行布局、44dp 控件与触控、选中与状态语义、手势排除） |
| `video/ui/overlay/PlayerControlSafeArea.kt` | `Features/Detail/PlayerControlSafeArea.swift` | 全屏竖屏隐藏状态栏时是否仍为刘海/开孔预留顶部安全区 |
| `video/ui/overlay/PlayerControlSizing.kt` | `Features/Detail/PlayerControlSizingPolicy.swift` | 播放器控件垂直点击扩展限制在 chrome 槽位内，水平触控策略不变 |
| `video/ui/overlay/PlayerControlsAutoHide.kt` | `Features/Detail/PlayerControlsAutoHide.swift` | 播放器控件自动隐藏超时选择（-1 永不、8/15/30 秒、其余默认） |
| `video/ui/overlay/PlayerOverlayModels.kt` | `Features/Player/PlayerOverlayModelsPolicy.swift` | 播放器覆盖层模型（26 字段调试信息、五分区与资源键、软件解码三形态判定、洞察等级 ATTENTION/UNAVAILABLE/LIVE、状态文案优先级、问题阈值 10s/5s/2s、HUD 门控） |
| `video/ui/overlay/PlayerProgressGlassHighlight.kt` | `Features/Detail/PlayerProgressGlassHighlightPolicy.swift` | 玻璃播放器轨道高光（不增加背景采样，不改变轨道尺寸和触摸区域） |
| `video/ui/overlay/PlayerSponsorSegmentsPanel.kt` | `Features/Detail/PlayerSponsorSegmentsPanelPolicy.swift` | 播放器 SponsorBlock 片段面板（片段列表、当前段高亮、分类开关、提交进度与操作） |
| `video/ui/overlay/PortraitPlayerChrome.kt` | `Features/Detail/PortraitPlayerChromePolicy.swift` | 竖屏播放器控件（播放暂停、字幕开关、选集、退出全屏、顶部渐变遮罩与自动隐藏） |
| `video/ui/overlay/PortraitProgressBar.kt` | `Features/Detail/PortraitProgressBarSpecPolicy.swift` | 竖屏进度条（触摸高与底部内边距按全屏缩放、空闲 2dp 拖动 8dp、轨道 0.3/0.55/0.9、提交进度钳 0..1、点击换算毫秒、duration<=0 禁手势、拖动禁用精细与吸附） |
| `video/ui/overlay/PortraitProgressBarLayoutPolicy.kt` | `Features/Detail/PortraitProgressBarLayoutPolicy.swift` | 竖屏进度条/气泡按 1600/840/600/默认 4 档宽度布局 |
| `video/ui/overlay/PortraitSubtitleOverlay.kt` | `Features/Detail/PortraitSubtitleOverlayPolicy.swift` | 竖屏字幕浮层（88/40/36dp 内边距、字幕轨可用与归属页 bvid/cid 判定） |
| `video/ui/overlay/SoftwareDecodeOverloadBanner.kt` | `Features/Detail/SoftwareDecodeOverloadBannerPolicy.swift` | 软解过载提示条（显示条件、建议降画质/切硬解、关闭、最大宽度与自动隐藏） |
| `video/ui/overlay/SpecialDanmakuThermalPolicy.kt` | `Features/Detail/SpecialDanmakuThermalPolicy.swift` | 按热控等级与活跃弹幕数量选择 0/60Hz/30Hz 最小帧间隔 |
| `video/ui/overlay/SubtitleControlModel.kt` | `Features/Detail/SubtitleControlModel.swift` | 字幕控制 UI 状态与回调模型 |
| `video/ui/overlay/TabletopDetailControls.kt` | `Features/Detail/TabletopDetailControlsPolicy.swift` | 桌面态下屏高度足够容纳最小下屏高度+控制栏且非伴随分栏时才停靠 |
| `video/ui/overlay/TopControlBar.kt` | `Features/Player/TopControlBarPolicy.swift` | 播放器顶栏（高度 48/56、标题跑马灯宽度判定、电量百分比与充电判定/低电告警、在线人数与画中画入口显隐、图标 22/20dp、竖屏/横屏布局与渐隐） |
| `video/ui/overlay/TopControlBarLayoutPolicy.kt` | `Features/Player/TopControlBarLayoutPolicy.swift` | 播放器顶栏操作显示策略、时钟/电量轮询条件与横屏抽屉标签解析 |
| `video/ui/overlay/VideoMiniPlayerMotion.kt` | `Features/Detail/VideoMiniPlayerMotionPolicy.swift` | 小窗转场动画（84/200/700/300/500ms 超时、960 帧边、0.82 手势上限与 0.04 立即预览阈值） |
| `video/ui/overlay/VideoOverlayChromeMotion.kt` | `Features/Player/VideoOverlayChromeMotion.swift` | 播放器遮罩/控制栏/锁屏按钮共用 200ms 动效规格 |
| `video/ui/overlay/VideoPlayerOverlay.kt` | `Features/Player/VideoPlayerOverlayPolicy.swift` | 播放器覆盖层（分集入口显隐、结束抽屉消费手势、投屏 URL 失败关闭与签名重载、DASH 时长回退、轮询 100/200/1000ms、播放按钮态、缓冲圈首帧与转场门控、全屏锁定视觉、底部进度条四态、自动隐藏与取消拖动、在线人数、续播宽限 350ms） |
| `video/ui/overlay/VideoPlayerOverlayContracts.kt` | `Features/Detail/VideoPlayerOverlayContractsPolicy.swift` | 播放器浮层契约默认值（字幕原生获取/已知标记、选集分页索引钳制与顺序播放） |
| `video/ui/overlay/VideoPlayerOverlayProgressState.kt` | `Features/Player/VideoPlayerOverlayProgressState.swift` | 播放器进度快照解析（结束态补齐时长） |
| `video/ui/overlay/VideoPlayerOverlayVisualPolicy.kt` | `Features/Detail/VideoPlayerOverlayVisualPolicy.swift` | 播放器覆盖层按窗口宽度尺寸规格、竖屏精简/全屏模式与底部全屏按钮判定 |
| `video/ui/overlay/VideoPlayerProgressContent.kt` | `Features/Detail/VideoPlayerProgressContentPolicy.swift` | 播放进度内容（当前/总时长/剩余文案、拖动进度预览、进度百分比与等宽数字） |
| `video/ui/overlay/VideoProgressBar.kt` | `Features/Detail/VideoProgressBarPolicy.swift` | 视频进度条（触感 24/150ms、摆锤闲置 85ms 与摆角渐近公式、分段与高能峰脊、赞助区间高亮、缩略图气泡高度与偏移钳制、玻璃胶囊与皮肤着色） |
| `video/ui/overlay/VideoProgressBarLayoutPolicy.kt` | `Features/Detail/VideoProgressBarLayoutPolicy.swift` | 进度条按窗口宽度分段尺寸与预览区高度 |
| `video/ui/overlay/VideoProgressScrubbingPolicy.kt` | `Features/Detail/VideoProgressScrubbingPolicy.swift` | 进度条精准拖动（上滑阈值/4 倍精度）、相对拖动锚点、边界重锚与吸附点解析 |
| `video/ui/overlay/ViewPointSegmentBar.kt` | `Features/Detail/ViewPointSegmentBarSpecPolicy.swift` | 章节分段条（15dp/10sp、灰底 0.45 与填充 0.48/0.74、播放头 1.5dp、分隔 2/1dp、点击换算章节命中与标签超宽等比缩放） |
| `video/ui/overlay/ViewPointSegmentBarPolicy.kt` | `Features/Detail/ViewPointSegmentBarPolicy.swift` | 章节分段归一化/命中/填充比例、比例/滚动布局选择与常驻章节条显示判定 |
| `video/ui/overlay/WeakNetworkPromptLearningPolicy.kt` | `Features/Detail/WeakNetworkPromptLearningPolicy.swift` | 弱网降画质提示灵敏度档位、冷却、Wi-Fi/移动网络分别学习与设置副标题 |
| `video/ui/overlay/WeakNetworkQualityDegradeBanner.kt` | `Features/Detail/WeakNetworkQualityDegradeBannerPolicy.swift` | 弱网降级提示（7.5s 单次/45s 3 次 4.5s 阈值、2.5s 欠载缓冲、8s 恢复消失与抑制条件） |
| `video/ui/pager/PortraitAudioPlaybackController.kt` | `Features/Detail/PortraitAudioPlaybackControllerPolicy.swift` | 竖屏播放器仅替换音频轨、保留视频轨/进度/播放状态，附音质选择与 CDN 偏好 |
| `video/ui/pager/PortraitCollectionPolicy.kt` | `Features/Detail/PortraitCollectionPolicy.swift` | 竖屏沉浸式合集/分 P 邻项解析、入口合集激活判定与播放信息匹配 |
| `video/ui/pager/PortraitCommentPresentationPolicy.kt` | `Features/Detail/PortraitCommentPresentationPolicy.swift` | 竖屏评论半屏可见性、播放器缩放/位移变换、下拉关闭与子评论 sheet 高度比例 |
| `video/ui/pager/PortraitCommentSheet.kt` | `Features/Detail/PortraitCommentSheetPolicy.swift` | 竖屏评论 Sheet 可见性（active 门控、评论面板与楼中楼可见性合并、宿主主面板显示） |
| `video/ui/pager/PortraitDetailSheet.kt` | `Features/Detail/PortraitDetailSheetPolicy.swift` | 竖屏详情抽屉（合集芯片分组、选中 0.14 强调色透明度与空分组隐藏） |
| `video/ui/pager/PortraitDetailVideoListPolicy.kt` | `Features/Detail/PortraitDetailVideoListPolicy.swift` | 竖屏详情相关视频列表优先稍后再看，否则推荐并过滤当前稿件 |
| `video/ui/pager/PortraitMainPlayerSyncPolicy.kt` | `Features/Detail/PortraitMainPlayerSyncPolicy.swift` | 竖屏/主播放器同步、退出恢复目标、进度提交节流与外部导航延迟恢复判定 |
| `video/ui/pager/PortraitPageGestureModifier.kt` | `Features/Detail/PortraitPageGestureModifierPolicy.swift` | 竖屏单页点击结果（清屏优先、TOGGLE_PLAY_PAUSE 切播放并唤出控件、其余切控件） |
| `video/ui/pager/PortraitPageSupplement.kt` | `Features/Detail/PortraitPageSupplementPolicy.swift` | 竖屏页 PlayerInfo/热度曲线按需加载门控与密度回退 |
| `video/ui/pager/PortraitPagerSwitchPolicy.kt` | `Features/Detail/PortraitPagerSwitchPolicy.swift` | 竖屏分页提交/加载结果应用、媒体 ID、封面与暂停图标、锁定/滚动门控、进度与推荐预取合并 |
| `video/ui/pager/PortraitPagerZoomAndKeyPolicy.kt` | `Features/Detail/PortraitPagerZoomAndKeyPolicy.swift` | 竖屏分页缩放与按键策略（双击缩放 1..2.5、重置、缩放指示与按键提示显隐） |
| `video/ui/pager/PortraitPlaybackAdvancePolicy.kt` | `Features/Player/PortraitPlaybackAdvancePolicy.swift` | 竖屏播放结束后按停止/重播/自动连播/循环选择下一页 |
| `video/ui/pager/PortraitPlaybackHistory.kt` | `Features/Player/PortraitPlaybackHistoryState.swift` | 竖屏分页播放历史条目状态（隐私/账号隔离、首播时间、进度去重与失败回滚） |
| `video/ui/pager/PortraitPrefetchWindowExecutor.kt` | `Features/Detail/PortraitPrefetchWindowExecutor.swift` | 竖屏滑动预取窗口在途任务管理（离开窗口取消、已在途不重复启动） |
| `video/ui/pager/PortraitProgressSyncPolicy.kt` | `Features/Detail/PortraitProgressSyncPolicy.swift` | 竖屏进度同步主体匹配、待提交 seek 保持、提交位置钳制与显示进度 |
| `video/ui/pager/PortraitRecommendationFeedLoader.kt` | `Features/Detail/PortraitRecommendationFeedLoaderPolicy.swift` | 竖屏续播推荐管线（Story 优先、首页回退、相关推荐兜底与尝试上限） |
| `video/ui/pager/PortraitSharePolicy.kt` | `Features/Player/PortraitSharePolicy.swift` | 竖屏分享文案标题+视频链接 |
| `video/ui/pager/PortraitVideoCoverLayer.kt` | `Features/Detail/PortraitVideoCoverLayerPolicy.swift` | 竖屏视频封面层（首帧前显示封面、裁切填充、淡出、加载门控与暗色滤镜） |
| `video/ui/pager/PortraitVideoEngagementSeed.kt` | `Features/Detail/PortraitVideoEngagementSeedPolicy.swift` | 详情→竖屏交接保留公开计数与已确认互动关系字段 |
| `video/ui/pager/PortraitVideoEngagementSession.kt` | `Features/Detail/PortraitVideoEngagementSessionPolicy.swift` | 竖屏互动会话（BV/AV 身份校验、6 种动作、强制刷新清已知与收藏夹脏检测） |
| `video/ui/pager/PortraitVideoLoadPolicy.kt` | `Features/Detail/PortraitVideoLoadPolicy.swift` | 竖屏播放目标画质、画质标签/菜单、页面播放身份、owner 解析与详情信息合并 |
| `video/ui/pager/PortraitVideoPager.kt` | `Features/Detail/PortraitVideoPagerPolicy.swift` | 竖屏 Pager（初始页 0/idx+1、交互门控、活动 aid 保底、悬浮层显隐/点击翻转与收藏动作） |
| `video/ui/pager/PortraitWifiPreloadQueue.kt` | `Features/Detail/PortraitWifiPreloadQueuePolicy.swift` | 竖屏仅 Wi-Fi 预加载队列（非计费 Wi-Fi 触发、预取数量、离页/省流取消、并发上限） |
| `video/ui/section/AiSummarySection.kt` | `Features/Detail/AiSummarySectionPolicy.swift` | AI 摘要区（存在才显示、默认折叠 3 行、展开收起、复制、重新生成与加载错误） |
| `video/ui/section/DanmakuViewportHost.kt` | `Features/Detail/DanmakuViewportHostPolicy.swift` | 弹幕视口宿主（平板样式布局注入、约束+系统密度+fillDisplayArea 参数与 px→dp 换算） |
| `video/ui/section/FullscreenRelatedVisibility.kt` | `Features/Detail/FullscreenRelatedVisibility.swift` | 全屏抽屉相关视频与队列可见性 |
| `video/ui/section/LandscapeUpVideosDrawerContent.kt` | `Features/Detail/LandscapeUpVideosDrawerContentPolicy.swift` | 横屏 UP 主投稿抽屉（分页加载、当前播放高亮、加载更多与空态） |
| `video/ui/section/OwnerDecoratedAvatar.kt` | `Features/Detail/OwnerDecoratedAvatarPolicy.swift` | UP 头像（头像框挂件 + 大会员/认证角标，角标取自已在播详情用户卡片） |
| `video/ui/section/PartResumeNoticeChip.kt` | `Features/Detail/PartResumeNoticePolicy.swift` | 分P续播提示左滑阈值、5 秒自动隐藏与仅允许向左拖出 |
| `video/ui/section/PlaybackResumeFeedback.kt` | `Features/Detail/PlaybackResumeFeedbackPolicy.swift` | 恢复播放提示展示门控、2 秒截止时间与底部内边距 |
| `video/ui/section/PlayerPageBackdrop.kt` | `Features/Detail/PlayerPageBackdropPolicy.swift` | 播放页背板（仅玻璃录制允许时捕获、折叠屏暂停、窗口坐标对齐与来源绑定） |
| `video/ui/section/PortraitExitFrame.kt` | `Features/Detail/PortraitExitFramePolicy.swift` | 竖屏退出帧交接（同会话仅一张 SDR 帧；84ms 超时；失败不阻塞返回；bvid/cid 匹配） |
| `video/ui/section/SharedDetailPlayerView.kt` | `Features/Detail/SharedDetailPlayerViewPolicy.swift` | 详情内联与竖屏全屏交接帧（切换前同步捕获，真实首帧前垫底，不伪造首帧） |
| `video/ui/section/SponsorVideoLinkDialog.kt` | `Features/Detail/SponsorVideoLinkDialogPolicy.swift` | SponsorBlock 视频链接提交弹窗（插件启用与数据源模式、载入提交成功失败状态、可复制链接） |
| `video/ui/section/VideoActionSection.kt` | `Features/Detail/VideoActionSectionPolicy.swift` | 视频操作区（三连长按/抬手、分享文案回退、7 基础操作数与 ≥6 项收紧间距/内边距） |
| `video/ui/section/VideoDanmakuRenderSurface.kt` | `Features/Detail/VideoDanmakuRenderSurfacePolicy.swift` | 弹幕渲染表面规格（被动覆盖层、视口、全屏字号、暂停保留帧、亮度、目标帧率、可见性） |
| `video/ui/section/VideoDanmakuRenderWorkState.kt` | `Features/Detail/VideoDanmakuRenderWorkState.swift` | 弹幕画面工作是否继续（分屏/PiP 可见继续，进后台停止） |
| `video/ui/section/VideoDetailMotionBudgetPolicy.kt` | `Features/Detail/VideoDetailMotionBudgetPolicy.swift` | 切 Tab/滚动时降低详情动效预算 |
| `video/ui/section/VideoDetailSecondaryButton.kt` | `Features/Detail/VideoDetailSecondaryButtonPolicy.swift` | 视频笔记与 AI 摘要共用次级按钮样式（M3 描边 / Miuix 最小高度 48dp） |
| `video/ui/section/VideoInfoDisplayPolicy.kt` | `Features/Detail/VideoInfoDisplayPolicy.swift` | 视频信息区入口显隐、紧凑布局、UP 统计文案、发布时间强调与荣誉徽标 |
| `video/ui/section/VideoInfoSection.kt` | `Features/Detail/VideoInfoSectionPolicy.swift` | 视频简介（URL/BV/话题/@ 四正则、descV2 UP 主链接与初始展开门控） |
| `video/ui/section/VideoNoteSection.kt` | `Features/Detail/VideoNoteSectionPolicy.swift` | 视频笔记区（已有+待加时间戳合并与草稿脏检查） |
| `video/ui/section/VideoOutputRouter.kt` | `Features/Player/VideoOutputRouter.swift` | 播放器唯一视频输出路由（直出 PlayerView / Anime4K surface）状态机 |
| `video/ui/section/VideoOwnerLiveBadge.kt` | `Features/Detail/VideoOwnerLiveBadgePolicy.swift` | UP 开播徽章显示条件、房间号从字段或直播 URL 解析与点击门控 |
| `video/ui/section/VideoPlayerDanmakuLoadPolicy.kt` | `Features/Detail/VideoPlayerDanmakuLoadPolicy.swift` | 弹幕加载时长等待、引擎同步动作与宿主效果门控 |
| `video/ui/section/VideoPlayerDanmakuSettingsCallbacks.kt` | `Features/Detail/VideoPlayerDanmakuSettingsCallbacksPolicy.swift` | 播放器弹幕设置回调（切换取反并写作用域、关闭即清屏、事件日志、滑杆即时预览） |
| `video/ui/section/VideoPlayerDesktopPointerHost.kt` | `Features/Detail/VideoPlayerDesktopPointerHostPolicy.swift` | 桌面指针与滚轮（0.95 步进/250ms 重置、±跳转、音量方向与 6px/250ms 悬停唤醒） |
| `video/ui/section/VideoPlayerGestureFeedback.kt` | `Features/Detail/VideoPlayerGestureFeedbackPolicy.swift` | 手势反馈（长按解锁 3.5s 自动隐藏与预览/取消/方向/恢复画面/倍速门控） |
| `video/ui/section/VideoPlayerSection.kt` | `Features/Detail/VideoPlayerSectionPolicy.swift` | 播放器分区主体（环境光与控制器取宿主或自建、恢复采用条件 bvid/cid/账号作用域、诊断报告与复制提示、CompositionLocal 注入与 liquidGlass 取 playerGlassEnabled、长按倍速门控与起始决策含清除锁定、缩放 1.0..2.5、反馈码与启动状态、手势与覆盖层组件清单） |
| `video/ui/section/VideoPlayerSectionContracts.kt` | `Features/Detail/VideoPlayerSectionContractsPolicy.swift` | 详情播放器分区契约（关联视频/分段/合集/高能看点/CDN 诊断/字幕模式与就绪判定） |
| `video/ui/section/VideoPlayerSectionEffects.kt` | `Features/Detail/VideoPlayerSectionEffectsPolicy.swift` | 播放器副作用规范（片尾倒计时五重门控、长按锁定倍速重施、0.001 阈值与锁屏清理） |
| `video/ui/section/VideoPlayerSectionHosts.kt` | `Features/Detail/VideoPlayerSectionHostsPolicy.swift` | 播放器宿主段（锁屏/画中画/文本输入阻断键盘动作、覆盖优先与首帧浮层门控） |
| `video/ui/section/VideoPlayerSectionOutputStage.kt` | `Features/Detail/VideoPlayerSectionOutputStagePolicy.swift` | 播放器输出舞台（直连/内联绑定条件、首帧与封面保持、音频与画中画判定） |
| `video/ui/section/VideoPlayerSectionPolicy.kt` | `Features/Detail/VideoPlayerSectionSpecPolicy.swift` | 播放器分区策略（初始控件 false/chrome 自动隐藏已处理 true、手势六态、卡顿日志 700ms、封面淡入 200ms/表面揭示 140ms、长按解锁 1000ms 与锁定区 96dp、前台恢复延迟 80ms/超时 1200ms、封面圆角/字幕偏移/灵敏度/可定位时长解析） |
| `video/ui/section/VideoPlayerSectionSuccessOverlay.kt` | `Features/Detail/VideoPlayerSectionSuccessOverlayPolicy.swift` | 播放成功态浮层（锁屏/手势/拖动/长按/缓冲抑制与启动加载门控） |
| `video/ui/section/VideoPlayerSubtitleControlCallbacks.kt` | `Features/Detail/VideoPlayerSubtitleControlCallbacksPolicy.swift` | 字幕总开关开启时按可用主/副轨选择默认显示模式，关闭回退 OFF |
| `video/ui/section/VideoPlayerSubtitleControls.kt` | `Features/Detail/VideoPlayerSubtitleControlsPolicy.swift` | 播放器字幕控制（自动偏好解析显示模式、可用性、字号档位、轨道标签与菜单入口） |
| `video/ui/section/VideoPlayerSurfaceRecoveryEffects.kt` | `Features/Detail/VideoPlayerSurfaceRecoveryEffectsPolicy.swift` | 播放器输出恢复（40×50ms 重绑、2×750ms 重试、450/180ms 纹理宽限与冗余重绑/恢复判定） |
| `video/ui/section/VideoPlayerTopBarPolicy.kt` | `Features/Player/VideoPlayerTopBarPolicy.swift` | 全屏 Home 按钮回调缺失时回退返回 |
| `video/ui/section/VideoPlayerUiLayoutPolicy.kt` | `Features/Detail/VideoPlayerUiLayoutPolicy.swift` | 播放器手势/恢复按钮/长按徽标尺寸与矮窗口收紧 |
| `video/ui/section/VideoPlayerZoomGestureModifier.kt` | `Features/Detail/VideoPlayerZoomGesturePolicy.swift` | 播放器双指缩放（0.86..5.35 橡皮筋 0.35、1.0/5.0 磁吸撞边、双指调速竞争阈值） |
| `video/ui/section/VideoSupplementSection.kt` | `Features/Detail/VideoSupplementSectionPolicy.swift` | 视频补充区（AI 总结与笔记入口、笔记保存门控、空态与错误文案） |
| `video/usecase/ConfirmedPlaybackData.kt` | `Features/Player/ConfirmedPlaybackDataPolicy.swift` | 详情确认分 P 后观看进度与取流并行、起播前仍等待进度确认 |
| `video/usecase/SponsorBlockUseCase.kt` | `Features/Detail/SponsorBlockUseCasePolicy.swift` | SponsorBlock 片段状态机（片段匹配、自动跳过 UUID 去重、否则显示跳过按钮） |
| `video/usecase/VideoEngagementRelationship.kt` | `Features/Detail/VideoEngagementRelationshipPolicy.swift` | 互动关系查询失败不再伪装成未投币/未收藏/未关注 |
| `video/usecase/VideoInteractionUseCase.kt` | `Features/Detail/VideoInteractionModels.swift` | 互动状态模型、三连结果摘要与点赞/收藏/关注/稍后再看切换规则 |
| `video/usecase/VideoPlaybackUseCase.kt` | `Features/Detail/VideoPlaybackUseCasePolicy.swift` | 播放用例（时长回退、看完缓存归零、并行引导条件、相关推荐 BV 回退、DASH 四条件与 seek 后恢复） |
| `video/util/VideoScreenshotUtils.kt` | `Features/Detail/VideoScreenshotUtilsPolicy.swift` | 视频截图工具（分辨率优先级 视频>表面>1x1、时间戳文件名与非法字符替换） |
| `video/viewmodel/AiSummaryRetryPolicy.kt` | `Features/Detail/AiSummaryRetryPolicy.swift` | AI 总结重试延迟序列、后台至少 15s 与可重试失败上限 2 次 |
| `video/viewmodel/AiSummaryUiPolicy.kt` | `Features/Detail/AiSummaryUiPolicy.swift` | AI 总结加载中/排队/登录/无语音/失败等提示状态与文案 |
| `video/viewmodel/BpxPlayerTrackMergePolicy.kt` | `Features/Player/BpxPlayerTrackMergePolicy.swift` | BPX 章节标记合入进度点、外挂字幕 cue 转换与虚拟字幕轨合并 |
| `video/viewmodel/CommentContentProjection.kt` | `Features/Detail/ReplyListProjection.swift` | 评论/楼中楼投影缓存与过滤（内容、规则与身份快照一致时复用结果） |
| `video/viewmodel/CommentMention.kt` | `Features/Comment/CommentMention.swift` | @ 提及位置/文本匹配与编辑后提及列表重算（UTF-16 偏移） |
| `video/viewmodel/CommentPaginationPolicy.kt` | `Features/Detail/CommentPaginationPolicy.swift` | 评论分页/楼中楼计数与排序模式纯判定（含 core-data 共享实现） |
| `video/viewmodel/CommentScrollMemory.kt` | `Features/Detail/CommentScrollMemory.swift` | 当前评论主体与排序会话位置保存/清空 |
| `video/viewmodel/CommentSearchLoader.kt` | `Features/Detail/CommentSearchLoaderPolicy.swift` | 评论搜索有界顺序加载的结果计数、请求上限与主/楼中楼游标校验 |
| `video/viewmodel/CommentSearchWorkGate.kt` | `Features/Detail/CommentSearchWorkGate.swift` | 评论搜索消费者许可集合与隐藏时跳过补拉请求 |
| `video/viewmodel/FavoriteSaveUiPolicy.kt` | `Features/Player/FavoriteSaveUiPolicy.swift` | 收藏夹选择变化后的收藏状态、计数增减与成员变更 |
| `video/viewmodel/PlaybackCompletionPolicy.kt` | `Features/Player/PlaybackCompletionPolicy.swift` | 播放完成行为到结束动作映射、自动续播优先级、重复模式与评论交互抑制 |
| `video/viewmodel/PlaybackResumeNoticePolicy.kt` | `Features/Detail/PlaybackResumeNoticePolicy.swift` | 续播位置提示条件/到达判定、分P续播提示模型与解析 |
| `video/viewmodel/PlayerToastPolicy.kt` | `Features/Player/PlayerToastPolicy.swift` | 播放器提示/清晰度居中高亮提示模型 |
| `video/viewmodel/RelatedVideoFilter.kt` | `Features/Detail/RelatedVideoFilter.swift` | 保留推荐接口尺寸信息与条目身份，同时复用视频过滤规则及过滤后的顺序 |
| `video/viewmodel/RelatedVideoPublicationGate.kt` | `Features/Player/RelatedVideoPublicationGate.swift` | 相关推荐等待主加载/发布许可并校验请求仍为当前代次 |
| `video/viewmodel/ReplyPreviewReactionViewModel.kt` | `Features/Detail/ReplyPreviewReactionViewModel.swift` | 预览/详情共用点赞点踩缓存（512 条 LRU、乐观更新、失败回滚与 pending 去重） |
| `video/viewmodel/ReplyTranslationViewModel.kt` | `Features/Detail/ReplyTranslationViewModel.swift` | 会话级评论翻译缓存（256 条 LRU、开关切显示、pending 去重与异步翻译结果写入） |
| `video/viewmodel/SponsorContributionDraftMemory.kt` | `Features/Detail/SponsorContributionDraftMemory.swift` | 显式边界筛选、默认值恢复与同稿件同分P 5 分钟内草稿记忆 |
| `video/viewmodel/SponsorContributionEditorState.kt` | `Features/Detail/SponsorContributionEditorState.swift` | 赞助跳过片段编辑阶段/草稿字段/UI 状态/动作与时间码解析格式化 |
| `video/viewmodel/SubReplyPageRequest.kt` | `Features/Detail/SubReplyPageRequest.swift` | 楼中楼分页下一页请求与失败重试请求保留 |
| `video/viewmodel/SubReplySortPolicy.kt` | `Features/Detail/SubReplySortPolicy.swift` | 楼中楼排序重置、发送回复插入/合并、发送结果归属与回写状态 |
| `video/viewmodel/VideoCodecSessionPolicy.kt` | `Features/Player/VideoCodecSessionPolicy.swift` | 编码族键归一化、会话级编码偏好/回退链与播放 URL 反查编码 |
| `video/viewmodel/VideoCommentCountPolicy.kt` | `Features/Detail/VideoCommentCountPolicy.swift` | 评论计数优先服务器权威值，详情种子回退与负值归零 |
| `video/viewmodel/VideoCommentLoadPolicy.kt` | `Features/Detail/VideoCommentLoadPolicy.swift` | 评论分页常量、骨架槽位估算、缓存键与进程级 LRU 首屏缓存 |
| `video/viewmodel/VideoCommentPagePreparation.kt` | `Features/Detail/VideoCommentPagePreparation.swift` | 评论首页置顶/热门/普通合并去重、置顶集合与已加载反应集合解析 |
| `video/viewmodel/VideoCommentViewModel.kt` | `Features/Detail/VideoCommentViewModelPolicy.swift` | 评论 ViewModel 策略（最热/最新 api 3/2、20 每页、主题键有效性、三类结果应用门控与根回复路由） |
| `video/viewmodel/VideoComposerDraftState.kt` | `Features/Detail/VideoComposerDraftState.swift` | 弹幕/评论草稿模型、会话草稿表更新/完成与按视频切换重置 |
| `video/viewmodel/VideoComposerViewModel.kt` | `Features/Detail/VideoComposerViewModel.swift` | 视频评论/弹幕草稿状态、主体绑定与发送事件 |
| `video/viewmodel/VideoDetailUiState.kt` | `Features/Detail/VideoDetailUiStatePolicy.swift` | 同一稿件/分 P 复用正文快照、新请求保留内容与分 P CID 选中判定 |
| `video/viewmodel/VideoDomainBinding.kt` | `Features/Detail/VideoDomainBinding.swift` | 视频主体代次变化时重新绑定领域状态 |
| `video/viewmodel/VideoEngagementViewModel.kt` | `Features/Detail/VideoEngagementViewModelPolicy.swift` | 视频互动状态（账号作用域相等、种子默认值、authoritativeSnapshot 三条件与 followingMids 单元素） |
| `video/viewmodel/VideoInteractionStatusRetry.kt` | `Features/Detail/VideoInteractionStatusRetry.swift` | 互动状态查询重试 3 次、递增延迟与 8 秒超时 |
| `video/viewmodel/VideoLoadTimeline.kt` | `Features/Detail/VideoLoadTimeline.swift` | 视频加载 11 阶段时间线记录、首帧需先请求播放器准备与请求令牌校验 |
| `video/viewmodel/VideoPlaybackPolicies.kt` | `Features/Detail/VideoPlaybackPoliciesPolicy.swift` | 播放策略（2.5/10/5s 超时、5s 看完与 -2 哨兵、CDN 故障切换轮转、空降跳过保播与听视频队列） |
| `video/viewmodel/VideoPlaybackUiState.kt` | `Features/Detail/VideoPlaybackUiStateModels.swift` | 播放 UI 状态（加载/成功/错误）、相关推荐加载状态与 CDN 线路摘要 |
| `video/viewmodel/VideoPlaybackViewModel.kt` | `Features/Detail/VideoPlaybackViewModelPolicy.swift` | 播放 ViewModel 策略（当前索引回退、续播下一分 P 跳过剧集/循环、前后可用性三层与下一个推荐抑制门控） |
| `video/viewmodel/VideoSubjectSnapshot.kt` | `Features/Detail/VideoSubjectSnapshot.swift` | 视频主体身份快照与代次推进判定 |
| `video/viewmodel/VideoSupplementViewModel.kt` | `Features/Detail/VideoSupplementViewModelPolicy.swift` | 详情补充信息按视频主体快照隔离加载，主体切换取消旧任务 |
| `watchlater/WatchLaterLayoutPolicy.kt` | `Features/WatchLater/WatchLaterLayoutPolicy.swift` | 列表最大宽度 480 与自适应列数计算；已接入 WatchLaterScreen 最大宽度约束 |
| `watchlater/WatchLaterPlaybackPolicy.kt` | `Features/WatchLater/WatchLaterPlaybackPolicy.swift` | 筛选（全部/未看完）、6 种排序、已看完判定、播放目标解析与管理操作文案；已接入 WatchLaterScreen 筛选/排序/清理已看完 |
| `watchlater/WatchLaterScreen.kt` | `Features/WatchLater/WatchLaterScreenSpecPolicy.swift` | 稍后再看页（时长格式化、封面 URL 协议修复、排序图标映射、删除错误码与关键词重试、退避 850ms 指数、全部播放起点、目标回退 cid>=0、标题模板、UiState 全字段与激活重载、标题过滤） |
| `wear/BiliPaiWearableListenerService.kt` | `Features/Player/BiliPaiWearableListenerPolicy.swift` | Wear OS 腕上遥控手机端（优先活跃视频播放器，否则后台听视频；隐私锁与主线程访问约束） |
| `wear/WearRemoteProtocol.kt` | `Features/Player/WearRemoteProtocol.swift` | 手表远控命令线值、播放状态快照 JSON 编解码与倍速循环 |
| `web/AnnualReportChild.kt` | `Features/Web/AnnualReportChildPolicy.swift` | 年度报告子窗口配置（JS/DOM 开、文件/内容访问关、主帧白名单与仅 https 子帧） |
| `web/AnnualReportPolicy.kt` | `Features/Web/AnnualReportPolicy.swift` | 年度报告活动期判断、URL 白名单、会话匹配与内嵌文档；已在活动期于 ProfileScreen 展示入口并打开官方页面 |
| `web/AnnualReportWindow.kt` | `Features/Web/AnnualReportWindowPolicy.swift` | 年度报告子窗口（返回回调拦截、进度条、加载错误提示、渲染进程丢失关闭与生命周期暂停） |
| `web/BilibiliToyWebPolicy.kt` | `Features/Web/BilibiliToyWebPolicy.swift` | Toy 页面 URL 识别、UA 标记拼接与 toy.navigate/window.open 桥接 shim |
| `web/BrowserWebView.kt` | `Features/Web/BrowserWebViewPolicy.swift` | 内置 WebView（统一移动端 UA、深浅主题上下文、短评申诉 URL 识别与滚动边界回调） |
| `web/ExternalWebFallback.kt` | `Features/Web/ExternalWebFallbackPolicy.swift` | 外部浏览器回退（Custom Tabs 常量与配色/分享项、通用浏览器探测、B 站域名判定内外部打开） |
| `web/InstantArticlePolicy.kt` | `Features/Web/InstantArticlePolicy.swift` | 外链资源扩展/交互路径过滤与极简阅读视频站、问卷站排除判断 |
| `web/InstantArticleScreen.kt` | `Features/Web/InstantArticleScreenPolicy.swift` | 即时文章页（VM 键 instant-article:url、三种状态路由与回退、文本缩放 1.0/1.15/0.9 三档与菜单文案、分享文本、复制与失败提示键） |
| `web/InstantArticleViewModel.kt` | `Features/Web/InstantArticleViewModelPolicy.swift` | 即时文章（5 状态、同 URL 非强制跳过、空块不可用、回退浏览器/原生重定向与三类失败文案） |
| `web/IsolatedWebBrowserActivity.kt` | `Features/Web/IsolatedWebBrowserActivityPolicy.swift` | 隔离网页浏览器（10 位 handler 标志位组合、允许判定与目标回退动作） |
| `web/LinkOpenGate.kt` | `Features/Web/LinkOpenGate.swift` | 800ms 点击窗口 + pending 互斥的外链打开闸门；已接入 WebScreen 外链打开回调，打开完成后释放 |
| `web/LinkPreviewPresentationPolicy.kt` | `Features/Web/LinkPreviewPresentationPolicy.swift` | 链接预览范围/自动加载模式、纯文本 URL 提取、可见数量与紧凑布局判定 |
| `web/PublicWebFallbackActivity.kt` | `Features/Web/PublicWebFallbackActivityPolicy.swift` | 公开网页回退容器（仅 https 外链、进度条、复制链接、外部浏览器打开与返回） |
| `web/PublicWebLinkPreviews.kt` | `Features/Web/PublicWebLinkPreviewsPolicy.swift` | 公开网页链接预览（9 类徽标文案、直播中区分、即时阅读切换与 7 种图标语义） |
| `web/WebCookiePolicy.kt` | `Features/Web/WebCookiePolicy.swift` | B 站网页 Cookie 目标域名校验、Cookie/过期 Cookie 构造、登录 Cookie 列表与第三方 Cookie 开关判断 |
| `web/WebCookieSync.kt` | `Features/Web/WebCookieSyncPolicy.swift` | B 站登录 Cookie 同步策略（多 Profile WebView 选择、登录 Cookie 名称、目标 URL） |
| `web/WebHostBridgeProvider.kt` | `Features/Web/WebHostBridgeProviderPolicy.swift` | Web 宿主桥（8 调用/参数键、web-host 权限、6 cookie 白名单、身份变更通知与 cookie 一致性校验、可见窗口计数） |
| `web/WebViewNavigationPolicy.kt` | `Features/Web/WebViewNavigationPolicy.swift` | 外链打开、站内放行、创作者周报/音乐详情/空间子页白名单、bilibili 深链转网页 URL；已接入 WebScreen WKWebView 导航决策 |
| `web/WebViewProcessTimerBudget.kt` | `Features/Web/WebViewProcessTimerBudget.swift` | 按活跃持有者集合管理 Web 计时器预算暂停状态 |
| `web/WebViewScreen.kt` | `Features/Web/WebViewScreenPolicy.swift` | Web 外壳（路由参数默认值、外链节流门与失败 toast w15_web_no_app、sheet 宿主条件、生命周期停启重载计数、保存态初值） |
| `widget/KeepsakeMoodWidgetPolicy.kt` | `Features/Profile/KeepsakeMoodWidgetPolicy.swift` | 纪念册小组件展示模型、问候语、每日一句与深链解析 |
| `widget/KeepsakeMoodWidgetProvider.kt` | `Features/Profile/KeepsakeMoodWidgetProviderPolicy.swift` | 纪念情绪小组件（prefs/偏移 10000 取模、shuffle 广播、5000ms 超时、问候拼接与请求码 201/202/203） |
| `widget/PlaybackWidgetProvider.kt` | `Features/Settings/PlaybackWidgetProviderPolicy.swift` | 播放小组件（播放暂停下一首、当前媒体标题封面、隐私锁隐藏内容、活跃播放器与后台音频回退） |
| `widget/WatchLaterBangumiWidgetPolicy.kt` | `Features/WatchLater/WatchLaterBangumiWidgetPolicy.swift` | 稍后再看/番剧微件标签、时间线映射、空态文案与并发发布决策 |
| `widget/WatchLaterBangumiWidgetProvider.kt` | `Features/WatchLater/WatchLaterBangumiWidgetProviderPolicy.swift` | 稍后再看番剧小组件（标签键、删除清理、8s 超时与世代号丢弃、切换标签需合法 id、隐私/登录/标签快照一致性、API31+ 滚动集合、空列表早退） |

## 各 feature 待转写缺口（按文件字节数取前 8 个未核销文件）
