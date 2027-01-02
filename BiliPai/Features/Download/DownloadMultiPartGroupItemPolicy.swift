import Foundation

/// 上游 download/DownloadMultiPartGroupItem.kt 的 Swift 对照：多 P/合集下载行（合集标题=标题·集标签或兜底第 N 集、普通集=P序号·标题、补全条件：非纯音频且非 collection: 组且 bvid 非空或 pgcSeasonId>0）。
func resolveMultiPartRowTitleSpec(taskTitle: String, episodeLabel: String?, fallbackIndex: Int, isCollectionGroup: Bool, sortIndex: Int?) -> String {
    let label = (episodeLabel ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    let rawTitle = taskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
    if isCollectionGroup {
        if !label.isEmpty && !rawTitle.isEmpty && rawTitle != label && !rawTitle.contains(label) { return "\(rawTitle) · \(label)" }
        if !label.isEmpty { return label }
        if !rawTitle.isEmpty { return rawTitle }
        return "第 \(fallbackIndex + 1) 集"
    }
    if !label.isEmpty { return label }
    let index = sortIndex ?? (fallbackIndex + 1)
    let prefix = index >= 1 && index < Int.max ? "P\(index)" : "P\(fallbackIndex + 1)"
    return "\(prefix) · \(rawTitle)"
}

func supportsMultiPartGroupSupplementSpec(isAudioOnly: Bool, groupKey: String, bvid: String, pgcSeasonId: Int64) -> Bool {
    !isAudioOnly && !groupKey.hasPrefix("collection:") && (!bvid.isEmpty || pgcSeasonId > 0)
}