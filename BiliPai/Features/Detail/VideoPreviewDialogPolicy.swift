import Foundation

/// 上游 home/components/VideoPreviewDialog.kt 的 Swift 对照：视频长按预览弹窗（封面可保存门控、屏蔽 UP 需 mid>0 与仅本地/本地加远端两模式）。
enum BlockCreatorModeSpec: String, Equatable, CaseIterable { case localOnly = "LOCAL_ONLY", localAndRemote = "LOCAL_AND_REMOTE" }

func shouldEnableSaveCoverActionSpec(coverUrl: String) -> Bool {
    !coverUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func shouldShowBlockCreatorActionSpec(creatorMid: Int64) -> Bool { creatorMid > 0 }

func resolveVideoPreviewMenuSpec(coverUrl: String, creatorMid: Int64, blockCreatorMode: BlockCreatorModeSpec) -> (canSaveCover: Bool, canBlockCreator: Bool, mode: BlockCreatorModeSpec) {
    (shouldEnableSaveCoverActionSpec(coverUrl: coverUrl), shouldShowBlockCreatorActionSpec(creatorMid: creatorMid), blockCreatorMode)
}