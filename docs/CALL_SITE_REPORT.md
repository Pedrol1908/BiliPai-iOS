# 调用点核销报告（静态可达性）

> 在文件级 `ported_verified` 基础上，进一步检查策略文件是否被真实 App 文件（205 个非策略文件）直接或经策略链传递引用。仅表示静态可达，不等于运行时已验证。

- 已核销策略文件总数：**1888**
- 调用点已接通（可达自 App 文件）：**56**
- 仍为仅策略文件（App 未引用/被整模块优化剥离）：**1832**
- 真实 App 文件数：**205**

## 已接通调用点的策略文件

| 上游文件 | Swift 对照 | 直接引用的 App 文件数 |
| --- | --- | --- |
| `agreement/UserAgreementGate.kt` | `Features/Agreement/UserAgreementGate.swift` | 1 |
| `agreement/UserAgreementStore.kt` | `Features/Agreement/UserAgreementStore.swift` | 0 |
| `agreement/UserAgreementTelemetryPolicy.kt` | `Features/Agreement/UserAgreementTelemetryPolicy.swift` | 0 |
| `agreement/UserAgreementText.kt` | `Features/Agreement/UserAgreementText.swift` | 0 |
| `appfunctions/BiliPaiAppFunctionPolicy.kt` | `Features/Intents/BiliPaiAppFunctionPolicy.swift` | 1 |
| `audio/lyrics/LyricsTimelinePolicy.kt` | `Features/Audio/LyricsTimelinePolicy.swift` | 1 |
| `audio/player/AudioNowPlayingSession.kt` | `Features/Audio/AudioNowPlayingSession.swift` | 1 |
| `audio/player/SleepTimerFadePolicy.kt` | `Features/Audio/SleepTimerFadePolicy.swift` | 1 |
| `bangumi/MyFollowStats.kt` | `Features/Bangumi/MyFollowStats.swift` | 1 |
| `bangumi/policy/MyFollowStatsDetailPolicy.kt` | `Features/Bangumi/MyFollowStatsDetailPolicy.swift` | 1 |
| `comment/CommentLikeFeedback.kt` | `Features/Comment/CommentLikeFeedbackPolicy.swift` | 1 |
| `common/ListLoadError.kt` | `Design/Palette.swift` | 75 |
| `common/VideoLazyKeyPolicy.kt` | `Features/Common/VideoLazyKeyPolicy.swift` | 1 |
| `download/BatchDownloadQueuePolicy.kt` | `Features/Download/BatchDownloadQueuePolicy.swift` | 1 |
| `download/DownloadCleanupPolicy.kt` | `Features/Download/DownloadCleanupPolicy.swift` | 1 |
| `download/DownloadPersistencePolicy.kt` | `Features/Download/DownloadPersistencePolicy.swift` | 1 |
| `download/DownloadProgressUpdateGate.kt` | `Features/Download/DownloadProgressUpdateGate.swift` | 1 |
| `download/DownloadQueuePolicy.kt` | `Features/Download/DownloadQueuePolicy.swift` | 1 |
| `download/DownloadRequestHeaders.kt` | `Features/Download/DownloadRequestHeaders.swift` | 1 |
| `download/DownloadResumePolicy.kt` | `Features/Download/DownloadResumePolicy.swift` | 1 |
| `download/DownloadRetryPolicy.kt` | `Features/Download/DownloadRetryPolicy.swift` | 2 |
| `download/DownloadTaskProgressPolicy.kt` | `Features/Download/DownloadProgressPolicy.swift` | 2 |
| `dynamic/DynamicDeletePolicy.kt` | `Features/Dynamic/DynamicDeletePolicy.swift` | 2 |
| `dynamic/components/DynamicTimePolicy.kt` | `Features/Dynamic/DynamicTimePolicy.swift` | 1 |
| `home/HomeSleepReminderPolicy.kt` | `Features/Home/HomeSleepReminderPolicy.swift` | 1 |
| `home/HomeViewModel.kt` | `Features/Home/HomeViewModelPolicy.swift` | 1 |
| `list/VideoProgressDisplayPolicy.kt` | `Features/Profile/VideoProgressDisplayPolicy.swift` | 1 |
| `login/LoginCookieImportPolicy.kt` | `Features/Login/LoginCookieImportPolicy.swift` | 1 |
| `plugin/AdFilterPlugin.kt` | `Features/Plugin/AdFilterPluginPolicy.swift` | 1 |
| `plugin/CdnOptimizationPolicy.kt` | `Features/Plugin/CdnOptimizationPolicy.swift` | 0 |
| `plugin/DanmakuEnhancePlugin.kt` | `Features/Plugin/DanmakuEnhancePluginPolicy.swift` | 1 |
| `plugin/EyeProtectionPolicy.kt` | `Features/Plugin/EyeProtectionPolicy.swift` | 0 |
| `privacy/PrivacyAuthenticationPolicy.kt` | `Features/Settings/PrivacyAuthenticationPolicy.swift` | 1 |
| `settings/AppThemeMode.kt` | `Features/Settings/AppThemeMode.swift` | 1 |
| `settings/AppUpdateAutoCheckGate.kt` | `Features/Settings/AppUpdateAutoCheckGate.swift` | 1 |
| `settings/DarkThemeSchedule.kt` | `Features/Settings/DarkThemeSchedule.swift` | 1 |
| `settings/SettingsSearchNavigationPolicy.kt` | `Features/Settings/SettingsSearchNavigationPolicy.swift` | 0 |
| `settings/SpacePrivacyPolicy.kt` | `Features/Settings/SpacePrivacyPolicy.swift` | 1 |
| `settings/screen/PlaybackSettingsScreen.kt` | `Features/Settings/PlaybackSettingsScreenPolicy.swift` | 1 |
| `share/ContentSharePayload.kt` | `Features/Share/ContentSharePayload.swift` | 1 |
| `story/StoryFeedPolicy.kt` | `Features/Story/StoryFeedPolicy.swift` | 1 |
| `video/danmaku/DanmakuManager.kt` | `Core/Danmaku/DanmakuManagerPolicy.swift` | 1 |
| `video/note/AiSummaryNoteDraftPolicy.kt` | `Features/Video/AiSummaryNoteDraftPolicy.swift` | 1 |
| `video/note/VideoNoteSharePolicy.kt` | `Features/Video/VideoNoteSharePolicy.swift` | 1 |
| `video/note/VideoNoteTagPolicy.kt` | `Features/Video/VideoNoteTagPolicy.swift` | 1 |
| `video/ocr/OnDeviceFrameOcrEngine.kt` | `Features/Detail/OnDeviceFrameOcrEnginePolicy.swift` | 1 |
| `video/playback/policy/VideoAbLoopPolicy.kt` | `Features/Player/VideoAbLoopPolicy.swift` | 1 |
| `video/postcard/VideoPostcardModels.kt` | `Features/Video/VideoPostcardModels.swift` | 1 |
| `video/ui/overlay/PiliCdnService.kt` | `Features/Detail/PiliCdnServicePolicy.swift` | 1 |
| `watchlater/WatchLaterLayoutPolicy.kt` | `Features/WatchLater/WatchLaterLayoutPolicy.swift` | 1 |
| `watchlater/WatchLaterPlaybackPolicy.kt` | `Features/WatchLater/WatchLaterPlaybackPolicy.swift` | 1 |
| `watchlater/WatchLaterScreen.kt` | `Features/WatchLater/WatchLaterScreenSpecPolicy.swift` | 1 |
| `web/AnnualReportPolicy.kt` | `Features/Web/AnnualReportPolicy.swift` | 1 |
| `web/ExternalWebFallback.kt` | `Features/Web/ExternalWebFallbackPolicy.swift` | 0 |
| `web/LinkOpenGate.kt` | `Features/Web/LinkOpenGate.swift` | 1 |
| `web/WebViewNavigationPolicy.kt` | `Features/Web/WebViewNavigationPolicy.swift` | 1 |

