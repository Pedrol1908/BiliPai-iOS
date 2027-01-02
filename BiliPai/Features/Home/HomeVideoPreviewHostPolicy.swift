import Foundation

/// 上游 home/HomeVideoPreviewHost.kt 的 Swift 对照：首页视频预览宿主（预览/分享/封面保存动作留在独立宿主，导航只上交点击回调；屏蔽作者确认）。
struct HomeVideoPreviewHostSpec: Equatable {
    var videoBvid: String
    var isPreviewVisible: Bool
    var hasPendingShare: Bool
    var showsBlockCreatorConfirm: Bool
    var blockCreatorMode: String
    var keepsActionsInIndependentHost: Bool = true
    var navigationConsumesClickCallback: Bool = true
}

func resolveHomeVideoPreviewHostSpec(bvid: String, previewVisible: Bool, pendingShare: Bool, blockMode: String) -> HomeVideoPreviewHostSpec {
    HomeVideoPreviewHostSpec(videoBvid: bvid, isPreviewVisible: previewVisible && !bvid.isEmpty, hasPendingShare: pendingShare, showsBlockCreatorConfirm: false, blockCreatorMode: blockMode)
}

func shouldConfirmHomeBlockCreator(reason: String) -> Bool { !reason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }