import Foundation

/// 上游 bangumi/BangumiDashManifestPolicy.kt 的 Swift 对照：为 web/PUGV DASH URL 生成设备内 MPD 的参数决策（保留缺失 segment_base 的音频轨）。
struct BangumiDashVideoInput: Equatable {
    var id: Int
    var baseUrl: String
    var backupUrl: [String]
    var codecs: String
    var bandwidth: Int

    init(id: Int = 0, baseUrl: String = "", backupUrl: [String] = [], codecs: String = "", bandwidth: Int = 0) {
        self.id = id
        self.baseUrl = baseUrl
        self.backupUrl = backupUrl
        self.codecs = codecs
        self.bandwidth = bandwidth
    }
}

typealias BangumiDashAudioInput = BangumiDashVideoInput

struct BangumiDashManifestParameters: Equatable {
    let durationMs: Int64
    let minBufferTimeMs: Int64
    let videoTrack: BangumiDashVideoInput
    let audioTracks: [BangumiDashAudioInput]
}

func resolveBangumiDashManifestParameters(dashMinBufferTime: Float, video: BangumiDashVideoInput?, videoUrl: String?, audio: BangumiDashAudioInput?, audioUrl: String?, durationMs: Int64) -> BangumiDashManifestParameters? {
    guard let resolvedVideoUrl = videoUrl?.trimmingCharacters(in: .whitespacesAndNewlines), !resolvedVideoUrl.isEmpty else { return nil }
    guard var manifestVideo = video else { return nil }
    manifestVideo.baseUrl = resolvedVideoUrl
    manifestVideo.backupUrl = []
    var manifestAudio: [BangumiDashAudioInput] = []
    if let audioUrl = audioUrl, !audioUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let audio = audio {
        var copy = audio
        copy.baseUrl = audioUrl
        copy.backupUrl = []
        manifestAudio = [copy]
    }
    let minBuffer = max(Int64(dashMinBufferTime * 1000), 1_500)
    return BangumiDashManifestParameters(durationMs: max(durationMs, 0), minBufferTimeMs: minBuffer, videoTrack: manifestVideo, audioTracks: manifestAudio)
}