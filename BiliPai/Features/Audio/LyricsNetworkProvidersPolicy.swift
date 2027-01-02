import Foundation

/// 上游 audio/lyrics/LyricsNetworkProviders.kt 的 Swift 对照：歌词网络源（网易云搜索 URL 关键词编码 title+artist、limit 10 offset 0、候选解析与按 id 获取、源优先级）。
let LYRICS_NETEASE_SEARCH_BASE = "https://music.163.com/api/search/get"
let LYRICS_SEARCH_LIMIT = 10

struct LyricsNetworkQuery: Equatable {
    var title: String
    var artist: String
    var durationMs: Int64?
}

struct LyricsCandidateSpec: Equatable {
    var provider: String
    var id: String
    var title: String
    var artist: String
    var album: String?
}

func buildNeteaseLyricsSearchUrl(title: String, artist: String) -> String {
    let keyword = "\(title) \(artist)"
    let encoded = keyword.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? keyword
    return "\(LYRICS_NETEASE_SEARCH_BASE)?s=\(encoded)&type=1&limit=\(LYRICS_SEARCH_LIMIT)&offset=0"
}

func resolveLyricsProviderOrder() -> [String] { ["NETEASE", "QQ", "KUGOU"] }

func shouldStopLyricsSearchAtFirstHit(hasCandidate: Bool, durationToleranceMs: Int64, candidateDeltaMs: Int64) -> Bool {
    hasCandidate && abs(candidateDeltaMs) <= max(durationToleranceMs, 0)
}