import Foundation

/// 上游 PremiumAudioPlaybackFailurePolicy.kt 的 Swift 对照：Hi-Res 音质解码类失败判定。
enum PremiumAudioPlaybackFailurePolicy {
    static let hiResAudioQuality = 30251
    static let decoderErrorCodes: Set<Int> = [4001, 4002, 4005, 4006, 4007]

    static func isPremiumAudioPlaybackFailure(errorCode: Int, selectedAudioQuality: Int, rendererName: String?, rendererSampleMimeType: String?) -> Bool {
        guard selectedAudioQuality == hiResAudioQuality else { return false }
        let name = rendererName ?? ""
        let mime = rendererSampleMimeType ?? ""
        let looksLikeAudio = name.lowercased().contains("audio") || mime.lowercased().hasPrefix("audio/")
        guard looksLikeAudio else { return false }
        return decoderErrorCodes.contains(errorCode)
    }
}