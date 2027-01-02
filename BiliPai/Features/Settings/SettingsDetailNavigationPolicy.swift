import Foundation

/// 上游 settings/SettingsDetailNavigation.kt 的 Swift 对照：设置详情导航条目（配色/字体/播放/网络等详情的标题、回退文案、图标角色与归属设置键；分节下推动作）。
enum SettingsDetailSection: String, CaseIterable, Equatable {
    case colors = "COLORS", text = "TEXT", playback = "PLAYBACK", network = "NETWORK", privacy = "PRIVACY"

    var fallbackTitle: String {
        switch self {
        case .colors: return "主题与配色"
        case .text: return "字体与显示大小"
        case .playback: return "播放与解码"
        case .network: return "网络与缓存"
        case .privacy: return "隐私与权限"
        }
    }

    var iconRole: String {
        switch self {
        case .colors: return "THEME_COLOR_PICKER"
        case .text: return "FONT_SIZE"
        case .playback: return "PLAY"
        case .network: return "NETWORK"
        case .privacy: return "LOCK"
        }
    }

    var settingKeys: [String] {
        switch self {
        case .colors: return ["appearance_theme_color", "appearance_theme_home_preview"]
        case .text: return ["appearance_font_size", "appearance_display_size"]
        case .playback: return ["playback_quality", "playback_decoder"]
        case .network: return ["network_cdn", "network_cache"]
        case .privacy: return ["privacy_mode", "privacy_permissions"]
        }
    }
}

func resolveSettingsDetailSectionForSettingKey(_ key: String) -> SettingsDetailSection? {
    SettingsDetailSection.allCases.first { $0.settingKeys.contains(key) }
}

func shouldPushSettingsDetailSectionOnTap() -> Bool { true }