import Foundation

/// 上游 settings/screen/FoldableUnfoldLivePreviewCard.kt 的 Swift 对照：折叠屏铰链磨砂动效预览卡（初始 98°、Flat 判定、Flip 悬停区与用户手动选择形态优先）。
let FOLDABLE_UNFOLD_PREVIEW_INITIAL_ANGLE = 98

struct FoldableUnfoldLivePreviewSpec: Equatable {
    var formFactor: String
    var angleDegrees: Int
    var isFlip: Bool
    var isFlat: Bool
    var isHover: Bool
    var userSelectedFormFactor: Bool
    var isPlayingDemo: Bool
}

func resolveFoldableUnfoldLivePreviewSpec(detectedFormFactor: String, previewFormFactor: String, userSelectedFormFactor: Bool, angleDegrees: Float, flatSettleDegrees: Float, hoverZoneMinDegrees: Float, hoverZoneMaxDegrees: Float, isPlayingDemo: Bool) -> FoldableUnfoldLivePreviewSpec {
    let effective = (userSelectedFormFactor || detectedFormFactor == "UNKNOWN") ? previewFormFactor : detectedFormFactor
    let rounded = Int(angleDegrees.rounded())
    let isFlip = effective == "FLIP"
    return FoldableUnfoldLivePreviewSpec(formFactor: effective, angleDegrees: rounded, isFlip: isFlip, isFlat: angleDegrees >= flatSettleDegrees, isHover: isFlip && angleDegrees >= hoverZoneMinDegrees && angleDegrees <= hoverZoneMaxDegrees, userSelectedFormFactor: userSelectedFormFactor, isPlayingDemo: isPlayingDemo)
}