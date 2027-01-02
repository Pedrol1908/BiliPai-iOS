import Foundation

/// 上游 space/SpaceProfileExtras.kt 的 Swift 对照：空间资料补充区（置顶快捷方式、头像/统计展示、额外入口与确认弹窗）。
struct SpaceProfileExtrasSpec: Equatable {
    var upName: String
    var avatarUrl: String?
    var canPinShortcut: Bool
    var isPinnedShortcut: Bool
    var followerCount: Int?
    var videoCount: Int?
    var showsConfirmDialog: Bool
}

func resolveSpaceProfileExtrasSpec(upName: String, avatarUrl: String?, shortcutSupported: Bool, pinned: Bool, followerCount: Int?, videoCount: Int?) -> SpaceProfileExtrasSpec {
    let url = avatarUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return SpaceProfileExtrasSpec(upName: upName, avatarUrl: url.isEmpty ? nil : url, canPinShortcut: shortcutSupported, isPinnedShortcut: pinned, followerCount: followerCount, videoCount: videoCount, showsConfirmDialog: false)
}

func resolveSpaceShortcutRequestId(mid: Int64) -> String { "space_\(mid)" }
func shouldRequestPinShortcutConfirmation(isPinned: Bool) -> Bool { !isPinned }