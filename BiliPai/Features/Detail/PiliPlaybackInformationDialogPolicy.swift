import Foundation

/// 上游 video/ui/overlay/PiliPlaybackInformationDialog.kt 的 Swift 对照：播放信息弹窗（清晰度/编码/分辨率/码率/CDN/丢帧等条目、复制全部、刷新与关闭）。
struct PiliPlaybackInformationEntrySpec: Equatable {
    var label: String
    var value: String
}

struct PiliPlaybackInformationDialogSpec: Equatable {
    var visible: Bool
    var entries: [PiliPlaybackInformationEntrySpec]
    var canCopy: Bool
    var canRefresh: Bool
    var isLoading: Bool
}

func resolvePiliPlaybackInformationDialogSpec(visible: Bool, qualityLabel: String, codecLabel: String, resolutionLabel: String, bitrateKbps: Int, cdnHost: String, droppedFrames: Int) -> PiliPlaybackInformationDialogSpec {
    let entries = [
        PiliPlaybackInformationEntrySpec(label: "清晰度", value: qualityLabel),
        PiliPlaybackInformationEntrySpec(label: "编码", value: codecLabel),
        PiliPlaybackInformationEntrySpec(label: "分辨率", value: resolutionLabel),
        PiliPlaybackInformationEntrySpec(label: "码率", value: bitrateKbps > 0 ? "\(bitrateKbps) kbps" : "-"),
        PiliPlaybackInformationEntrySpec(label: "CDN", value: cdnHost.isEmpty ? "-" : cdnHost),
        PiliPlaybackInformationEntrySpec(label: "丢帧", value: "\(max(droppedFrames, 0))")
    ]
    return PiliPlaybackInformationDialogSpec(visible: visible, entries: entries, canCopy: true, canRefresh: visible, isLoading: false)
}

func resolvePiliPlaybackInformationCopyText(_ entries: [PiliPlaybackInformationEntrySpec]) -> String {
    entries.map { "\($0.label): \($0.value)" }.joined(separator: "\n")
}