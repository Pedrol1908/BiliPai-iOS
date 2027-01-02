import Foundation

/// 上游 download/DownloadQualityDialog.kt 的 Swift 对照：下载清晰度选择弹窗（VIP 清晰度判定、选项选中与确认回传）。
func requiresDownloadVipQuality(qualityId: Int, vipQualityIds: Set<Int> = []) -> Bool {
    vipQualityIds.contains(qualityId)
}

struct DownloadQualityDialogSpec: Equatable {
    var selectedQualityId: Int
    var options: [Int]
    var vipQualityIds: [Int]
    var requiresVip: Bool
    var confirmEnabled: Bool
}

func resolveDownloadQualityDialogSpec(selectedQualityId: Int, options: [Int], vipQualityIds: Set<Int>) -> DownloadQualityDialogSpec {
    let selected = options.contains(selectedQualityId) ? selectedQualityId : (options.first ?? selectedQualityId)
    return DownloadQualityDialogSpec(selectedQualityId: selected, options: options, vipQualityIds: vipQualityIds.sorted(), requiresVip: requiresDownloadVipQuality(qualityId: selected, vipQualityIds: vipQualityIds), confirmEnabled: options.contains(selected))
}

func resolveDownloadQualityConfirmId(selectedQualityId: Int, options: [Int]) -> Int? {
    options.contains(selectedQualityId) ? selectedQualityId : nil
}