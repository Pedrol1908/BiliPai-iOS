import Foundation

/// 上游 plugin/ContentFilterHistoryPreference.kt 的 Swift 对照：已过滤内容历史入口的标题/副标题/路由与导航容器跳转语义。
struct ContentFilterHistoryPreferenceSpec: Equatable {
    var title: String = "已过滤内容历史"
    var subtitle: String = "查看被内容过滤规则屏蔽的视频、动态和直播"
    var routeBase: String = "content_filter_history"
    var iconRole: String = "CONTENT_FILTER_HISTORY"
    var opensInSettingsNavigationContainer: Bool = true
}

func resolveContentFilterHistoryPreferenceSpec() -> ContentFilterHistoryPreferenceSpec {
    ContentFilterHistoryPreferenceSpec()
}

func shouldOpenContentFilterHistoryPreference(enabled: Bool) -> Bool { enabled }