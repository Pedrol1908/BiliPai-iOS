import Foundation

/// 上游 video/screen/VideoDetailCommonOverlayAdapter.kt 的 Swift 对照：详情通用浮层挂载（互动选择、投币弹窗内容键、外部播放队列 Sheet 展示）。
struct VideoDetailCoinDialogInput: Equatable {
    var visible: Bool
    var subjectId: String
    var accountSession: String
    var currentCoinCount: Int
    var userBalance: Double?
    var coinLimit: Int
}

func resolveVideoDetailCoinDialogContentKey(_ input: VideoDetailCoinDialogInput) -> String {
    "\(input.subjectId)|\(input.accountSession)"
}

func shouldShowVideoDetailCoinDialog(_ input: VideoDetailCoinDialogInput) -> Bool { input.visible }

func resolveVideoDetailQueuePresentation(requireRealtimeHaze: Bool) -> ExternalPlaylistQueueSheetPresentation {
    resolveExternalPlaylistQueueSheetPresentation(requireRealtimeHaze: requireRealtimeHaze)
}

func resolveInteractiveChoiceSelectionTarget(edgeId: Int, targetCid: Int64) -> (edgeId: Int, targetCid: Int64) { (edgeId, targetCid) }