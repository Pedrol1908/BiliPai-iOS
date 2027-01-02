import Foundation

/// 上游 settings/UiSkinCompositionPreview.kt 的 Swift 对照：皮肤合成预览（首页实景/个人页两 Tab、9 个图层路径字段、#RRGGBB 回退解析与深色默认前景 白色/0xFF1F2329）。
enum SkinPreviewTabSpec: String, Equatable, CaseIterable {
    case home = "HOME", profile = "PROFILE"

    var label: String {
        switch self {
        case .home: return "首页实景"
        case .profile: return "个人页"
        }
    }
}

func parsePreviewColor(_ value: String?, fallbackHex: UInt32) -> UInt32 {
    guard let raw = value?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else { return fallbackHex }
    var hex = raw.uppercased()
    if hex.hasPrefix("#") { hex.removeFirst() }
    if hex.hasPrefix("0X") { hex.removeFirst(2) }
    guard hex.count == 6 || hex.count == 8, let parsed = UInt32(hex, radix: 16) else { return fallbackHex }
    return hex.count == 6 ? (parsed | 0xFF000000) : parsed
}

func previewDefaultForegroundHex(darkMode: Bool) -> UInt32 { darkMode ? 0xFFFFFFFF : 0xFF1F2329 }

struct UiSkinCompositionLayersSpec: Equatable {
    var bottomBarTrimImagePath: String?
    var drawerBottomTrimImagePath: String?
    var topAtmosphereImagePath: String?
    var topTabBackgroundImagePath: String?
    var profileBackgroundImagePath: String?
    var profileSquaredBackgroundImagePath: String?
    var profileVideoBackgroundPath: String?
    var sideBackgroundImagePath: String?
    var publishIconImagePath: String?
    var bottomBarIconCount: Int
    var hasBottomBarIcons: Bool
    var hasTopAtmosphere: Bool
}

func resolveUiSkinCompositionLayersSpec(assetFiles: [String: String], paths: [String?], iconPaths: [String?], darkMode: Bool) -> UiSkinCompositionLayersSpec {
    let resolvedPaths = paths.map { path -> String? in
        guard let path = path else { return nil }
        let resolved = assetFiles[path] ?? path
        return resolved.isEmpty ? nil : resolved
    }
    let resolvedIcons = iconPaths.compactMap { path -> String? in
        guard let path = path else { return nil }
        let resolved = assetFiles[path] ?? path
        return resolved.isEmpty ? nil : resolved
    }
    func at(_ index: Int) -> String? { index < resolvedPaths.count ? resolvedPaths[index] : nil }
    let topAtmosphere = at(2)
    return UiSkinCompositionLayersSpec(bottomBarTrimImagePath: at(0), drawerBottomTrimImagePath: at(1), topAtmosphereImagePath: topAtmosphere, topTabBackgroundImagePath: at(3), profileBackgroundImagePath: at(4), profileSquaredBackgroundImagePath: at(5), profileVideoBackgroundPath: at(6), sideBackgroundImagePath: at(7), publishIconImagePath: at(8), bottomBarIconCount: resolvedIcons.count, hasBottomBarIcons: !resolvedIcons.isEmpty, hasTopAtmosphere: topAtmosphere != nil)
}