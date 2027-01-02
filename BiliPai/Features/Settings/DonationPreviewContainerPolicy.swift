import Foundation

/// 上游 settings/DonationPreviewContainer.kt 的 Swift 对照：赞赏码预览展开动画（紧凑/预览两锚点间插值、低模糊预算降级、降低动效直接切换、点击空白收起）。
struct DonationPreviewRect: Equatable {
    var x: Float
    var y: Float
    var width: Float
    var height: Float
}

struct DonationPreviewContainerSpec: Equatable {
    var expanded: Bool
    var progress: Float
    var usesBlur: Bool
    var animatesTransition: Bool
    var dismissOnOutsideTap: Bool = true
}

func resolveDonationPreviewRect(compact: DonationPreviewRect, preview: DonationPreviewRect, progress: Float) -> DonationPreviewRect {
    let p = min(max(progress, 0), 1)
    return DonationPreviewRect(x: compact.x + (preview.x - compact.x) * p, y: compact.y + (preview.y - compact.y) * p, width: compact.width + (preview.width - compact.width) * p, height: compact.height + (preview.height - compact.height) * p)
}

func resolveDonationPreviewContainerSpec(expanded: Bool, lowBlurBudgetForced: Bool, componentMotionEnabled: Bool, reduceMotion: Bool) -> DonationPreviewContainerSpec {
    DonationPreviewContainerSpec(expanded: expanded, progress: expanded ? 1 : 0, usesBlur: !lowBlurBudgetForced, animatesTransition: componentMotionEnabled && !reduceMotion)
}

func shouldDismissDonationPreviewOnBack(expanded: Bool) -> Bool { expanded }