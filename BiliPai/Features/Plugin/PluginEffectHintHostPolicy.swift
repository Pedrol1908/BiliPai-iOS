import Foundation

/// 上游 plugin/PluginEffectHintHost.kt 的 Swift 对照：插件生效提示条（按效果类型映射图标、自动消失时长、上下滑入淡出、状态栏安全区与最大宽度）。
struct PluginEffectHintSpec: Equatable {
    var effectType: String
    var iconName: String
    var visible: Bool
    var autoDismissMillis: Int64
    var slidesVertically: Bool = true
    var appliesStatusBarPadding: Bool = true
    var maxWidthDp: Float = 360
}

func resolvePluginEffectHintIcon(effectType: String) -> String {
    switch effectType {
    case "chat", "comment": return "chat_bubble_outline"
    case "dark", "theme": return "dark_mode"
    case "filter": return "filter_list"
    default: return "extension"
    }
}

func resolvePluginEffectHintSpec(effectType: String, visible: Bool, autoDismissMillis: Int64 = 3000) -> PluginEffectHintSpec {
    PluginEffectHintSpec(effectType: effectType, iconName: resolvePluginEffectHintIcon(effectType: effectType), visible: visible, autoDismissMillis: max(autoDismissMillis, 0))
}

func shouldAutoDismissPluginEffectHint(_ millisSinceShown: Int64, spec: PluginEffectHintSpec) -> Bool {
    spec.visible && spec.autoDismissMillis > 0 && millisSinceShown >= spec.autoDismissMillis
}