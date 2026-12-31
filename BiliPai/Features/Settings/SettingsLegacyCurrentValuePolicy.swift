import Foundation

/// 上游 SettingsLegacyCurrentValuePolicy.kt 的 Swift 对照：历史设置搜索条目当前值推导。
struct SettingsLegacyUiState: Equatable {
    var themeSelection: AppUiStyle = .material3
    var themeModeLabel: String = ""
    var homeFeedCardWidthPresetLabel: String = ""
    var isBottomBarFloating: Bool = false
    var bottomBarLabelMode: Int = 0
    var hwDecode: Bool = false
    var cacheSize: String = ""
    var androidNativeLiquidGlassEnabled: Bool = false
    var appFontSizePresetLabel: String = ""
    var gestureSensitivity: Int = 0
    var bottomBarSearchEnabled: Bool = false
    var tabletUseSidebar: Bool = false
}

enum SettingsLegacyCurrentValuePolicy {
    static func legacySettingsCurrentValue(settingId: String, state: SettingsLegacyUiState) -> String {
        switch settingId {
        case "legacy.001", "legacy.038":
            return (state.themeSelection == .miuix ? "Miuix" : "Material 3") + " · " + state.themeModeLabel
        case "legacy.002", "legacy.046":
            return state.homeFeedCardWidthPresetLabel
        case "legacy.003", "legacy.015":
            var parts: [String] = [state.isBottomBarFloating ? "悬浮底栏" : "贴底底栏"]
            switch state.bottomBarLabelMode {
            case 0: parts.append("图标与文字")
            case 1: parts.append("仅图标")
            case 2: parts.append("仅文字")
            default: break
            }
            return parts.joined(separator: " · ")
        case "legacy.004", "legacy.014", "legacy.047":
            return state.hwDecode ? "硬件优先" : "软件优先"
        case "legacy.009", "legacy.023":
            return state.cacheSize
        case "legacy.039":
            return state.androidNativeLiquidGlassEnabled ? "开启" : "关闭"
        case "legacy.043":
            return state.appFontSizePresetLabel
        case "legacy.050":
            return String(state.gestureSensitivity)
        case "legacy.056":
            return state.bottomBarSearchEnabled ? "开启" : "关闭"
        case "legacy.057":
            switch state.bottomBarLabelMode {
            case 0: return "图标与文字"
            case 1: return "仅图标"
            case 2: return "仅文字"
            default: return ""
            }
        case "legacy.060":
            return state.tabletUseSidebar ? "侧边导航栏" : "底部导航栏"
        default:
            return ""
        }
    }
}