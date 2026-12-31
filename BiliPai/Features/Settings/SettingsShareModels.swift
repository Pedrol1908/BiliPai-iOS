import Foundation

/// 上游 SettingsShareModels.kt 的 Swift 对照：设置分享/导入导出配置模型与预览/结果/会话结构。
let SETTINGS_SHARE_SCHEMA_VERSION = 1

struct SettingsShareDeviceDebugInfo: Codable, Equatable {
    var androidSdkInt: Int
    var androidRelease: String
    var securityPatch: String = ""
    var manufacturer: String
    var brand: String
    var model: String
    var device: String
    var product: String
    var hardware: String
    var displayId: String
    var widthPixels: Int
    var heightPixels: Int
    var density: Float
    var densityDpi: Int
    var scaledDensity: Float
    var xdpi: Float
    var ydpi: Float
    var widthDp: Float
    var heightDp: Float
    var smallestWidthDp: Int
    var fontScale: Float
    var uiModeNight: Bool
    var uiPresetValue: Int
    var uiPresetName: String
    var androidNativeVariantValue: Int
    var androidNativeVariantName: String
    var appVersionName: String
    var appVersionCode: Int64
}

struct SettingsShareSections: Codable, Equatable {
    var appearance: [String: String] = [:]
    var playback: [String: String] = [:]
    var gesture: [String: String] = [:]
    var danmaku: [String: String] = [:]
    var navigation: [String: String] = [:]
}

struct SettingsShareProfile: Codable, Equatable {
    var schemaVersion: Int = SETTINGS_SHARE_SCHEMA_VERSION
    var app: String = "BiliPai"
    var appVersion: String
    var exportedAtIso: String
    var profileName: String
    var sections: SettingsShareSections = SettingsShareSections()
    var deviceDebug: SettingsShareDeviceDebugInfo? = nil
}

enum SettingsShareSection: String, CaseIterable, Equatable {
    case appearance, playback, gesture, danmaku, navigation
    var wireKey: String { rawValue }
    var label: String {
        switch self {
        case .appearance: return "外观"
        case .playback: return "播放"
        case .gesture: return "手势"
        case .danmaku: return "弹幕"
        case .navigation: return "导航"
        }
    }
}

struct SettingsShareEntryDefinition: Equatable {
    let storageKey: String
    let section: SettingsShareSection
}

struct SettingsShareImportPreview: Equatable {
    let profileName: String
    let importableSections: [SettingsShareSection]
    let skippedKeys: [String]
}

struct SettingsShareApplyResult: Equatable {
    let appliedKeys: [String]
    let skippedKeys: [String]
}

struct SettingsShareExportArtifact: Equatable {
    let fileName: String
    let json: String
    let profile: SettingsShareProfile
}

struct SettingsShareImportSession: Equatable {
    let profile: SettingsShareProfile
    let preview: SettingsShareImportPreview
    let rawJson: String
}

struct SavedSettingsProfile: Equatable {
    let name: String
    let fileName: String
    let exportedAtIso: String
}