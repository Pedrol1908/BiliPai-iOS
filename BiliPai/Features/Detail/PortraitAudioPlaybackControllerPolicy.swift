import Foundation

/// 上游 video/ui/pager/PortraitAudioPlaybackController.kt 的 Swift 对照：竖屏播放器仅替换音频轨、保留视频轨/进度/播放状态，附带音质选择与 CDN 偏好。
struct PortraitAudioSelection: Equatable {
    var preferenceId: Int
    var audioUrl: String
    var codec: String = ""
}

struct PortraitAudioSourceSwitchResult: Equatable {
    var videoUrl: String
    var audioUrl: String
    var selection: PortraitAudioSelection
}

func shouldSwitchPortraitPlaybackAudioSource(currentVideoUrl: String, mediaId: String, requestedAudioQuality: Int, selectedAudioUrl: String?) -> Bool {
    if currentVideoUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || mediaId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return false }
    if requestedAudioQuality == 0 && selectedAudioUrl == nil { return false }
    guard let url = selectedAudioUrl?.trimmingCharacters(in: .whitespacesAndNewlines), !url.isEmpty else { return false }
    return true
}

func resolvePortraitAudioSourceSwitchResult(currentVideoUrl: String, mediaId: String, requestedAudioQuality: Int, selection: PortraitAudioSelection?) -> PortraitAudioSourceSwitchResult? {
    guard let selection = selection, shouldSwitchPortraitPlaybackAudioSource(currentVideoUrl: currentVideoUrl, mediaId: mediaId, requestedAudioQuality: requestedAudioQuality, selectedAudioUrl: selection.audioUrl) else { return nil }
    return PortraitAudioSourceSwitchResult(videoUrl: currentVideoUrl, audioUrl: selection.audioUrl, selection: selection)
}

/// 切音轨复用当前播放器实例；保留播放位置与播放状态由调用方负责，本函数只表示无需重建视频轨。
func shouldReusePortraitVideoTrackForAudioSwitch() -> Bool { true }

func resolvePortraitAudioSwitchDolbyRequirement(isDolbySupported: Bool, isSoftwareDecodeRequired: Bool) -> (supported: Bool, softwareDecoded: Bool) {
    (isDolbySupported, isSoftwareDecodeRequired)
}