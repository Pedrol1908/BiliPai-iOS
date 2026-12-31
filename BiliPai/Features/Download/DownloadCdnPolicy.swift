import Foundation

/// 上游 DownloadCdnPolicy.kt 的 Swift 对照：下载 CDN 候选/备份、纯音频批量音轨与切换 CDN 判定。
let MAX_DOWNLOAD_CDN_CANDIDATES = 3

struct DashMediaTrack: Equatable {
    var baseUrl: String = ""
    var backupUrl: [String] = []
    var id: Int = 0
    var bandwidth: Int64 = 0
}

enum DownloadCdnFailure: Equatable {
    case httpStatus(Int)
    case rangeMismatch
    case trackIntegrity
    case retryable
    case other
}

enum DownloadCdnPolicy {
    private static func isHttpUrl(_ raw: String) -> Bool {
        guard let url = URL(string: raw), let scheme = url.scheme?.lowercased(), (scheme == "http" || scheme == "https"), url.host != nil else { return false }
        return true
    }

    static func downloadCdnCandidates(preferred: String, primary: String, backups: [String]) -> [String] {
        var seen = Set<String>()
        return ([preferred, primary] + backups).filter { isHttpUrl($0) && seen.insert($0).inserted }
    }

    static func downloadBackupUrls(track: DashMediaTrack, primary: String) -> [String] {
        downloadCdnCandidates(preferred: track.baseUrl, primary: "", backups: track.backupUrl).filter { $0 != primary }
    }

    private static func matchesDownloadUrl(primary: String, track: DashMediaTrack) -> Bool {
        ([track.baseUrl] + track.backupUrl).contains(primary)
    }

    static func downloadVideoBackupUrls(tracks: [DashMediaTrack], primary: String) -> [String] {
        guard let track = tracks.first(where: { matchesDownloadUrl(primary: primary, track: $0) }) else { return [] }
        return downloadBackupUrls(track: track, primary: primary)
    }

    static func downloadAudioBackupUrls(tracks: [DashMediaTrack], primary: String) -> [String] {
        guard let track = tracks.first(where: { matchesDownloadUrl(primary: primary, track: $0) }) else { return [] }
        return downloadBackupUrls(track: track, primary: primary)
    }

    static func allDownloadAudioTracks(audio: [DashMediaTrack], dolby: [DashMediaTrack], flac: DashMediaTrack?) -> [DashMediaTrack] {
        audio + dolby + (flac.map { [$0] } ?? [])
    }

    static func downloadAudioForBatch(audio: [DashMediaTrack], dolby: [DashMediaTrack], flac: DashMediaTrack?, dolbySupported: Bool) -> (String, [String])? {
        let candidates = dolbySupported ? (dolby.isEmpty ? audio : dolby) : audio
        guard let track = candidates.first(where: { isHttpUrl($0.baseUrl) }) else { return nil }
        let url = track.baseUrl
        return (url, downloadBackupUrls(track: track, primary: url))
    }

    static func shouldSwitchDownloadCdn(_ failure: DownloadCdnFailure) -> Bool {
        switch failure {
        case .httpStatus(let code):
            return [401, 403, 404, 410, 416].contains(code) || code >= 500
        case .rangeMismatch, .trackIntegrity, .retryable: return true
        case .other: return false
        }
    }
}