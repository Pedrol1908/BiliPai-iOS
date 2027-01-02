import Foundation

/// 上游 video/ui/overlay/PiliPlayerMenuSession.kt 的 Swift 对照：Pili 播放菜单会话（首个清晰度的去重编码列表、已选轨道编解码回退、音效控制回调身份可用性）。
func resolvePiliAvailableCodecIds(videos: [(id: Int, codecs: String)]) -> [String] {
    guard let quality = videos.first?.id else { return [] }
    var result: [String] = []
    for video in videos where video.id == quality {
        let codec = video.codecs.trimmingCharacters(in: .whitespacesAndNewlines)
        if !codec.isEmpty && !result.contains(codec) { result.append(codec) }
    }
    return result
}

func resolvePiliSelectedVideoCodec(codecs: String?, mimeType: String?) -> String? {
    if let codec = codecs, !codec.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return codec }
    switch mimeType {
    case "video/avc": return "avc1"
    case "video/hevc": return "hev1"
    case "video/av01": return "av01"
    case "video/dolby-vision": return "dvh1"
    default: return nil
    }
}

func resolveAudioEffectControlAvailability(currentEffectId: String?, callbackEffectId: String, granted: Bool, readEnabled: () -> Bool) -> Bool? {
    if currentEffectId != callbackEffectId { return nil }
    if !granted { return false }
    return readEnabled()
}

struct PiliPlayerMenuSessionDefaultsSpec: Equatable {
    var audioEffectPreset: String = "OFF"
    var bluetoothSafeGainEnabled: Bool = true
    var bluetoothDisconnectRewindEnabled: Bool = true
    var bluetoothMediaButtonBehavior: String = "QUEUE_TRACK"
    var bluetoothHeadphoneHiResPolicyEnabled: Bool = false
    var audioSyncOffsetMs: Int = 0
    var monoAudioEnabled: Bool = false
}