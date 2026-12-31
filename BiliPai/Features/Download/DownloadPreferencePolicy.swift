import Foundation

/// 上游 DownloadPreferencePolicy.kt 的 Swift 对照：批量缓存画质偏好与纯音频选项。
enum DownloadPreferencePolicy {
    static let batchAudioQualityId = 0

    static func isBatchAudioDownloadQuality(_ qualityId: Int) -> Bool {
        qualityId == batchAudioQualityId
    }

    static func appendBatchAudioDownloadOption(_ qualities: [(Int, String)], audioLabel: String) -> [(Int, String)] {
        if qualities.contains(where: { isBatchAudioDownloadQuality($0.0) }) { return qualities }
        return qualities + [(batchAudioQualityId, audioLabel)]
    }

    static func resolvePreferredDownloadQuality(availableQualities: [Int], preferredQuality: Int?, currentQuality: Int) -> Int {
        if preferredQuality == batchAudioQualityId, availableQualities.contains(batchAudioQualityId) {
            return batchAudioQualityId
        }
        guard let preferredQuality else { return currentQuality }
        let videoQualities = availableQualities.filter { !isBatchAudioDownloadQuality($0) }
        if videoQualities.isEmpty { return availableQualities.first ?? currentQuality }
        return videoQualities.filter { $0 <= preferredQuality }.max() ?? videoQualities.min() ?? currentQuality
    }
}
