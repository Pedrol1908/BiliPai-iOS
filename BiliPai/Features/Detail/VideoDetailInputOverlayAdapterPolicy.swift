import Foundation

/// 上游 video/screen/VideoDetailInputOverlayAdapter.kt 的 Swift 对照：详情输入浮层适配（状态栏内边距含隐藏场景、横竖屏模式、草稿发送可用性与 IME 联动）。
struct VideoDetailInputOverlayAdapterSpec: Equatable {
    var appliesStatusBarPadding: Bool = true
    var ignoresStatusBarVisibility: Bool = true
    var isLandscape: Bool
    var canSend: Bool
    var draftLength: Int
    var showsMentionSuggestions: Bool
    var usesImeInset: Bool = true
}

func resolveVideoDetailInputOverlayAdapterSpec(portrait: Bool, draft: String, hasMentionQuery: Bool) -> VideoDetailInputOverlayAdapterSpec {
    let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
    return VideoDetailInputOverlayAdapterSpec(isLandscape: !portrait, canSend: !trimmed.isEmpty, draftLength: trimmed.count, showsMentionSuggestions: hasMentionQuery)
}

func shouldUseFullscreenInputOverlay(isLandscape: Bool) -> Bool { isLandscape }