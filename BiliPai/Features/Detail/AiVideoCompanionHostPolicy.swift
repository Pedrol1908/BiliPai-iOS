import Foundation

/// 上游 video/companion/AiVideoCompanionHost.kt 的 Swift 对照：AI 视频伴侣宿主句柄（插件启用且有活跃播放器才可用；打开时聚焦输入；捕获帧/快照、跳转、追加笔记草稿）。
struct VideoCompanionHostHandle: Equatable {
    var bvid: String
    var cid: Int64
    var enabled: Bool
    var hasActivePlayer: Bool
    var focusRequesterAvailable: Bool = true
    var supportsCaptureFrame: Bool = true
    var supportsSeek: Bool = true
    var supportsAppendNoteBlocks: Bool = true
}

func resolveVideoCompanionHostHandle(bvid: String, cid: Int64, pluginEnabled: Bool, hasActivePlayer: Bool, hasNoteBlocks: Bool) -> VideoCompanionHostHandle {
    let id = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    let enabled = pluginEnabled && !id.isEmpty && cid > 0 && hasActivePlayer
    return VideoCompanionHostHandle(bvid: id, cid: cid, enabled: enabled, hasActivePlayer: hasActivePlayer, supportsAppendNoteBlocks: hasNoteBlocks)
}

func shouldFocusVideoCompanionInputOnOpen() -> Bool { true }
func shouldCaptureVideoCompanionSnapshotOnlyWithActivePlayer() -> Bool { true }