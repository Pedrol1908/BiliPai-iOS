import Foundation

/// 上游 settings/HomeCardSettingsPreview.kt 的 Swift 对照：首页卡片设置预览（时长样式、列数、卡片文案与标题行数、预览尺寸与无素材回退）。
struct HomeCardSettingsPreviewSpec: Equatable {
    var durationStyle: String
    var columns: Int
    var titleMaxLines: Int
    var previewWidthDp: Float
    var usesStaticSample: Bool = true
    var clearsSemantics: Bool = true
}

func resolveHomeCardSettingsPreviewSpec(durationStyle: String, columns: Int, previewWidthDp: Float, titleMaxLines: Int = 2) -> HomeCardSettingsPreviewSpec {
    HomeCardSettingsPreviewSpec(durationStyle: durationStyle, columns: min(max(columns, 1), 4), titleMaxLines: min(max(titleMaxLines, 1), 3), previewWidthDp: max(previewWidthDp, 0))
}

func resolveHomeCardDurationLabel(seconds: Int, style: String) -> String {
    let s = max(seconds, 0)
    switch style.uppercased() {
    case "MIN_SEC": return String(format: "%d:%02d", s / 60, s % 60)
    case "TOTAL_MIN": return "\(s / 60) 分钟"
    default: return String(format: "%d:%02d", s / 60, s % 60)
    }
}