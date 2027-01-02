import Foundation

/// 上游 settings/DonateDialog.kt 的 Swift 对照：捐赠弹窗弹簧（刚度 500、无回弹阻尼比 1.0、可见阈值 0.001 与进度不越过端点的弹簧参数）。
let DONATION_DIALOG_STIFFNESS: Float = 500
let DONATION_DIALOG_DAMPING_RATIO: Float = 1.0
let DONATION_DIALOG_VISIBILITY_THRESHOLD: Float = 0.001

struct DonationDialogSpringSpec: Equatable {
    var stiffness: Float = DONATION_DIALOG_STIFFNESS
    var dampingRatio: Float = DONATION_DIALOG_DAMPING_RATIO
    var visibilityThreshold: Float = DONATION_DIALOG_VISIBILITY_THRESHOLD
    var visible: Bool
    var progress: Float
}

func resolveDonateDialogSpringSpec(visible: Bool, progress: Float) -> DonationDialogSpringSpec {
    DonationDialogSpringSpec(visible: visible, progress: min(max(progress, 0), 1))
}

func shouldDismissDonateDialogOnBack(progress: Float) -> Bool { progress <= 0.5 }