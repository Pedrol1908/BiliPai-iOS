import Foundation

/// 上游 download/DownloadPreferenceControls.kt 的 Swift 对照：下载偏好状态（画质选择、弹幕/字幕勾选默认取上次记忆值，未记忆默认开启）。
struct DownloadPreferenceState: Equatable {
    var selectedQuality: Int
    var includeDanmaku: Bool
    var includeSubtitle: Bool
}

func resolveDownloadPreferenceState(rememberSelection: Bool, savedIncludeDanmaku: Bool, savedIncludeSubtitle: Bool, initialQuality: Int, savedQuality: Int) -> DownloadPreferenceState {
    let quality = rememberSelection ? savedQuality : initialQuality
    let danmaku = rememberSelection ? savedIncludeDanmaku : true
    let subtitle = rememberSelection ? savedIncludeSubtitle : true
    return DownloadPreferenceState(selectedQuality: max(quality, 0), includeDanmaku: danmaku, includeSubtitle: subtitle)
}

func resolveDownloadPreferenceOptions(_ state: DownloadPreferenceState) -> DownloadOptionFlags {
    DownloadOptionFlags(includeDanmaku: state.includeDanmaku, includeSubtitle: state.includeSubtitle)
}

func shouldPersistDownloadPreferenceRememberSelection(rememberSelection: Bool) -> Bool { rememberSelection }