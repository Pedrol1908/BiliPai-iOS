import Foundation

/// 上游 video/ui/components/PlayerSelectionPopup.kt 的 Swift 对照：播放器选项弹窗（5 种定位、最大高 440dp、最小宽 120dp、最大宽 288dp 与玻璃宿主判定）。
enum PlayerListPopupPlacementSpec: String, Equatable, CaseIterable {
    case center = "CENTER", start = "START", end = "END", endBottom = "END_BOTTOM", anchorEnd = "ANCHOR_END"
}

struct PlayerSelectionPopupSpec: Equatable {
    var title: String
    var showsTitle: Bool
    var placement: PlayerListPopupPlacementSpec
    var maxHeightDp: Float
    var minWidthDp: Float
    var maxWidthDp: Float
    var usesGlassHost: Bool
}

func resolvePlayerSelectionPopupSpec(title: String, showTitle: Bool, placement: PlayerListPopupPlacementSpec, glassHostAvailable: Bool, independentWindow: Bool, maxHeightDp: Float = 440) -> PlayerSelectionPopupSpec {
    PlayerSelectionPopupSpec(title: title, showsTitle: showTitle && !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, placement: placement, maxHeightDp: maxHeightDp, minWidthDp: 120, maxWidthDp: 288, usesGlassHost: glassHostAvailable && !independentWindow)
}