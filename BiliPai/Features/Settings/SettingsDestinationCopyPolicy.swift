import Foundation

/// 上游 settings/SettingsDestinationCopy.kt 的 Swift 对照：设置目的地文案单一来源（分类入口、分组行与搜索索引共用标题与摘要，避免多入口漂移）。
struct SettingsDestinationCopySpec: Equatable {
    var title: String
    var summary: String
}

let SETTINGS_DESTINATION_COPY: [String: (title: String, summary: String)] = [
    "INTERFACE_THEME": ("外观与主题", "主题、色彩与界面外观"),
    "NAVIGATION": ("导航布局", "底栏、首页分类栏、搜索分类和平板侧边栏"),
    "PLAYBACK_QUALITY": ("播放与画质", "播放器、画质与解码"),
    "PRIVACY": ("隐私与权限", "无痕模式、权限与数据保护"),
    "ABOUT": ("支持与关于", "帮助、更新与开源许可")
]

func resolveSettingsDestinationCopy(_ target: String, fallbackTitle: String = "设置", fallbackSummary: String = "") -> SettingsDestinationCopySpec {
    if let entry = SETTINGS_DESTINATION_COPY[target] {
        return SettingsDestinationCopySpec(title: entry.title, summary: entry.summary)
    }
    return SettingsDestinationCopySpec(title: fallbackTitle, summary: fallbackSummary)
}