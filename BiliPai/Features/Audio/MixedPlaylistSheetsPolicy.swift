import Foundation

/// 上游 audio/local/MixedPlaylistSheets.kt 的 Swift 对照：混合歌单弹窗（新建名称 40 字上限与去空白非空确认、曲目操作面板可选动作与创建/选择面板状态）。
let LOCAL_AUDIO_PLAYLIST_NAME_MAX_CHARS = 40

struct CreateMixedPlaylistDialogSpec: Equatable {
    var name: String
    var canCreate: Bool
    var trimmedName: String?
}

func resolveCreateMixedPlaylistDialogSpec(name: String) -> CreateMixedPlaylistDialogSpec {
    let limited = String(name.prefix(LOCAL_AUDIO_PLAYLIST_NAME_MAX_CHARS))
    let trimmed = limited.trimmingCharacters(in: .whitespacesAndNewlines)
    return CreateMixedPlaylistDialogSpec(name: limited, canCreate: !trimmed.isEmpty, trimmedName: trimmed.isEmpty ? nil : trimmed)
}

struct TrackMixActionSheetSpec: Equatable {
    var title: String
    var subtitle: String?
    var canRemoveFromPlaylist: Bool
    var canAddToListenBlacklist: Bool
}

func resolveTrackMixActionSheetSpec(title: String, subtitle: String, canRemove: Bool, canBlacklist: Bool) -> TrackMixActionSheetSpec {
    let sub = subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
    return TrackMixActionSheetSpec(title: title, subtitle: sub.isEmpty ? nil : sub, canRemoveFromPlaylist: canRemove, canAddToListenBlacklist: canBlacklist)
}

func resolveAddToMixedPlaylistEmptyState(playlistCount: Int) -> Bool { playlistCount <= 0 }