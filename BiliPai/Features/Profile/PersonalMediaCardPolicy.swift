import Foundation

/// 上游 personal/PersonalMediaCard.kt 的 Swift 对照：个人媒体卡（封面比例、标题、选中态、多选高亮、底部操作与应用动作反馈）。
struct PersonalMediaCardSpec: Equatable {
    var mediaId: String
    var title: String
    var coverUrl: String?
    var aspectRatio: Float = 16.0 / 9.0
    var selected: Bool
    var selectionMode: Bool
    var canLongPress: Bool = true
    var actionLabel: String?
}

func resolvePersonalMediaCardSpec(mediaId: String, title: String, coverUrl: String?, selected: Bool, selectionMode: Bool) -> PersonalMediaCardSpec {
    let url = coverUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return PersonalMediaCardSpec(mediaId: mediaId, title: title, coverUrl: url.isEmpty ? nil : url, selected: selected, selectionMode: selectionMode, actionLabel: selected ? "已选择" : nil)
}

func shouldTogglePersonalMediaCardSelection(isSelectionMode: Bool) -> Bool { isSelectionMode }