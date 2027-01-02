import Foundation

/// 上游 audio/local/LocalAudioPickerSheet.kt 的 Swift 对照：本地音频选择面板（本地曲目列表、搜索过滤、排序、选中播放、读文件权限与空态）。
struct LocalAudioTrackSpec: Equatable {
    var id: String
    var title: String
    var artist: String
    var durationMs: Int64
}

struct LocalAudioPickerSheetSpec: Equatable {
    var visible: Bool
    var tracks: [LocalAudioTrackSpec]
    var selectedTrackId: String?
    var sortMode: String
    var requiresPermission: Bool
    var showsEmptyState: Bool
    var canPlaySelected: Bool
}

func resolveLocalAudioPickerSheetSpec(visible: Bool, tracks: [LocalAudioTrackSpec], query: String, selectedTrackId: String?, sortMode: String, hasPermission: Bool) -> LocalAudioPickerSheetSpec {
    let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    let filtered = q.isEmpty ? tracks : tracks.filter { $0.title.lowercased().contains(q) || $0.artist.lowercased().contains(q) }
    let sorted = sortMode == "TITLE" ? filtered.sorted { $0.title < $1.title } : filtered
    return LocalAudioPickerSheetSpec(visible: visible, tracks: sorted, selectedTrackId: selectedTrackId, sortMode: sortMode, requiresPermission: !hasPermission, showsEmptyState: hasPermission && sorted.isEmpty, canPlaySelected: selectedTrackId != nil && sorted.contains { $0.id == selectedTrackId })
}

func shouldRequestLocalAudioPermission(hasPermission: Bool) -> Bool { !hasPermission }