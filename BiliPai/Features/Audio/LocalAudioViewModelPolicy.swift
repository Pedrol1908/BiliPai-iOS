import Foundation

/// 上游 audio/local/LocalAudioViewModel.kt 的 Swift 对照：本地音频 ViewModel（状态默认值、浏览页签切换、权限拒绝置位/清除、扫描互斥门控与开始重置、扫描成功/失败消息键、快照应用仅覆盖曲目/文件夹/歌单/设置）。
let LOCAL_AUDIO_DEFAULT_BROWSE_TAB = "ALL_SONGS"

struct LocalAudioUiStateSpec: Equatable {
    var tracks: [String] = []
    var folders: [String] = []
    var localPlaylists: [String] = []
    var settingsApplied: Bool = false
    var browseTab: String = LOCAL_AUDIO_DEFAULT_BROWSE_TAB
    var isScanning: Bool = false
    var scanProgress: Int = 0
    var permissionDenied: Bool = false
}

func shouldStartLocalAudioScanSpec(isScanJobActive: Bool) -> Bool {
    !isScanJobActive
}

func resolveLocalAudioScanStartStateSpec(_ state: LocalAudioUiStateSpec) -> LocalAudioUiStateSpec {
    var next = state
    next.permissionDenied = false
    next.isScanning = true
    next.scanProgress = 0
    return next
}

func resolveLocalAudioScanDoneMessageSpec(count: Int) -> String {
    "已扫描并导入 \(count) 首本地音频"
}

func resolveLocalAudioScanFailureMessageSpec(rawMessage: String?) -> String {
    let trimmed = (rawMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "扫描完成，没有找到本地音频" : rawMessage!
}

func resolveLocalAudioSnapshotApplySpec(_ state: LocalAudioUiStateSpec, tracks: [String], folders: [String], playlists: [String], settingsApplied: Bool) -> LocalAudioUiStateSpec {
    var next = state
    next.tracks = tracks
    next.folders = folders
    next.localPlaylists = playlists
    next.settingsApplied = settingsApplied
    return next
}

func resolveLocalAudioSelectBrowseTabSpec(_ state: LocalAudioUiStateSpec, tab: String) -> LocalAudioUiStateSpec {
    var next = state
    next.browseTab = tab
    return next
}