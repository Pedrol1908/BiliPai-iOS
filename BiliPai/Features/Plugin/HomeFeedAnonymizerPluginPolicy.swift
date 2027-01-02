import Foundation

/// 上游 plugin/HomeFeedAnonymizerPlugin.kt 的 Swift 对照：首页匿名化插件（隐藏 UP 主名称/头像、占位替换、开关与说明、应用于 feed 项）。
let HOME_FEED_ANONYMIZER_PLUGIN_ID = "HOME_FEED_ANONYMIZER"

struct HomeFeedAnonymizerPluginSpec: Equatable {
    var id: String = HOME_FEED_ANONYMIZER_PLUGIN_ID
    var enabled: Bool
    var hidesUploaderName: Bool = true
    var hidesUploaderAvatar: Bool = true
    var placeholderName: String = "匿名UP主"
    var requiresRestart: Bool = false
}

func resolveHomeFeedAnonymizerPluginSpec(enabled: Bool) -> HomeFeedAnonymizerPluginSpec {
    HomeFeedAnonymizerPluginSpec(enabled: enabled)
}

func anonymizeHomeFeedUploaderName(_ name: String, enabled: Bool) -> String { enabled ? "匿名UP主" : name }
func shouldHideHomeFeedUploaderAvatar(_ enabled: Bool) -> Bool { enabled }