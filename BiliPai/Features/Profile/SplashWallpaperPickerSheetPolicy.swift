import Foundation

/// 上游 profile/SplashWallpaperPickerSheet.kt 的 Swift 对照：开屏/主页壁纸选择器（SPLASH / HOME / HOME_DARK 三目标、主页目标判定与选中态保存门控）。
enum WallpaperPickerTargetSpec: String, Equatable, CaseIterable {
    case splash = "SPLASH", home = "HOME", homeDark = "HOME_DARK"
}

struct SplashWallpaperPickerSheetSpec: Equatable {
    var target: WallpaperPickerTargetSpec
    var isHomeTarget: Bool
    var isDarkHomeTarget: Bool
    var selectedUrl: String?
    var canConfirmSelection: Bool
    var showsClearAction: Bool
}

func resolveSplashWallpaperPickerSheetSpec(target: WallpaperPickerTargetSpec, selectedUrl: String?, isLoading: Bool, errorMessage: String?) -> SplashWallpaperPickerSheetSpec {
    let url = selectedUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return SplashWallpaperPickerSheetSpec(target: target, isHomeTarget: target == .home || target == .homeDark, isDarkHomeTarget: target == .homeDark, selectedUrl: url.isEmpty ? nil : url, canConfirmSelection: !isLoading && !url.isEmpty, showsClearAction: !url.isEmpty)
}