import Foundation

/// 上游 video/ui/section/VideoDetailSecondaryButton.kt 的 Swift 对照：视频笔记与 AI 摘要共用次级按钮样式（M3 描边按钮 / Miuix 原生按钮最小高度 48dp、弹性按压）。
enum VideoDetailSecondaryButtonStyle: String, Equatable {
    case material3Outlined = "material3_outlined"
    case miuixNative = "miuix_native"
}

func resolveVideoDetailSecondaryButtonStyle(uiStyleRaw: String) -> (style: VideoDetailSecondaryButtonStyle, minHeightDp: Float?, elasticPress: Bool) {
    let style: VideoDetailSecondaryButtonStyle = uiStyleRaw.lowercased() == "miuix" ? .miuixNative : .material3Outlined
    return (style, style == .miuixNative ? 48 : nil, true)
}

func shouldEnableVideoDetailSecondaryButton(enabled: Bool) -> Bool { enabled }